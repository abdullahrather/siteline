<?php

namespace App\Models;

use App\Enums\JobStatus;
use Carbon\CarbonImmutable;
use Database\Factories\WorkOrderFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\Storage;

/**
 * A job: work for a customer at one of their sites, done by one or more team members.
 * Called a work order in code, because Laravel's queue already uses "jobs".
 *
 * @property JobStatus $status
 * @property CarbonImmutable|null $starts_at
 * @property CarbonImmutable|null $ends_at
 * @property CarbonImmutable|null $status_changed_at
 * @property string|null $signature_path
 * @property string|null $signed_by
 * @property CarbonImmutable|null $signed_at
 * @property CarbonImmutable $updated_at
 * @property-read Company $company
 * @property-read Customer $customer
 * @property-read Site $site
 * @property-read Collection<int, ChecklistItem> $checklistItems
 * @property-read Collection<int, TimeEntry> $timeEntries
 * @property-read Collection<int, JobPhoto> $photos
 */
#[Fillable(['title', 'description', 'status', 'starts_at', 'ends_at'])]
class WorkOrder extends Model
{
    /** @use HasFactory<WorkOrderFactory> */
    use HasFactory, HasUuids;

    protected function casts(): array
    {
        return [
            'status' => JobStatus::class,
            'starts_at' => 'immutable_datetime',
            'ends_at' => 'immutable_datetime',
            'status_changed_at' => 'immutable_datetime',
            'signed_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    protected static function booted(): void
    {
        // A status changed in the office counts from now, unless the time it was made is given.
        static::updating(function (self $job) {
            if ($job->isDirty('status') && ! $job->isDirty('status_changed_at')) {
                $job->status_changed_at = CarbonImmutable::now();
            }
        });
        // Photos and the signature go with the job.
        static::deleted(fn (self $job) => Storage::deleteDirectory($job->folder()));
    }

    /**
     * The jobs a device keeps offline: from a week ago to a month ahead.
     *
     * @param  Builder<self>  $query
     */
    public function scopeInOfflineWindow(Builder $query): void
    {
        $query->whereBetween('starts_at', [now()->subWeek(), now()->addMonth()]);
    }

    /** @return BelongsTo<Customer, $this> */
    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    /** @return BelongsTo<Site, $this> */
    public function site(): BelongsTo
    {
        return $this->belongsTo(Site::class);
    }

    /** @return HasMany<ChecklistItem, $this> */
    public function checklistItems(): HasMany
    {
        return $this->hasMany(ChecklistItem::class)->orderBy('position');
    }

    /** @return BelongsTo<Company, $this> */
    public function company(): BelongsTo
    {
        return $this->belongsTo(Company::class);
    }

    /** @return HasMany<TimeEntry, $this> */
    public function timeEntries(): HasMany
    {
        return $this->hasMany(TimeEntry::class)->orderBy('started_at');
    }

    /** @return HasMany<JobPhoto, $this> */
    public function photos(): HasMany
    {
        return $this->hasMany(JobPhoto::class)->orderBy('taken_at');
    }

    /** Where the job's files are kept on the local disk. */
    public function folder(): string
    {
        return "jobs/{$this->id}";
    }

    /**
     * Makes the checklist match [items] in that order: items with a known id keep their tick,
     * new ones are added, and the rest go.
     *
     * @param  list<array{id?: string|null, label: string}>  $items
     */
    public function replaceChecklist(array $items): void
    {
        $existing = $this->checklistItems()->get()->keyBy('id');
        $kept = [];
        foreach ($items as $position => $item) {
            $checklistItem = $existing->get($item['id'] ?? '') ?? $this->checklistItems()->make();
            $checklistItem->fill(['position' => $position, 'label' => $item['label']])->save();
            $kept[] = $checklistItem->id;
        }
        $this->checklistItems()->whereNotIn('id', $kept)->delete();
        // A removed item fires no model events, so mark the job changed for syncing devices.
        $this->touch();
    }

    /** The relations the job resource shows. */
    public const DETAILS = ['customer', 'site', 'assignees', 'checklistItems', 'timeEntries.user', 'photos.user'];

    /** @return BelongsToMany<User, $this> */
    public function assignees(): BelongsToMany
    {
        return $this->belongsToMany(User::class)->orderBy('name');
    }

    /** @param Builder<self> $query */
    public function scopeAssignedTo(Builder $query, User $user): void
    {
        $query->whereHas('assignees', fn (Builder $assignees) => $assignees->whereKey($user->id));
    }
}
