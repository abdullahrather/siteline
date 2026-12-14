<?php

namespace App\Models;

use App\Enums\InvoiceStatus;
use App\Enums\JobStatus;
use App\Events\JobsChanged;
use Carbon\CarbonImmutable;
use Closure;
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
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Facades\Storage;

/**
 * A job: work for a customer at one of their sites, done by one or more team members.
 * Called a work order in code, because Laravel's queue already uses "jobs".
 *
 * @property string $company_id
 * @property JobStatus $status
 * @property CarbonImmutable|null $starts_at
 * @property CarbonImmutable|null $ends_at
 * @property CarbonImmutable|null $status_changed_at
 * @property string|null $work_notes
 * @property CarbonImmutable|null $work_notes_changed_at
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
 * @property-read Collection<int, Material> $materials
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
            'work_notes_changed_at' => 'immutable_datetime',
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

        // Screens and devices showing the job fetch it again; once per request, after the response.
        static::saved(fn (self $job) => $job->announceChange(fn () => $job->assigneeIds()));
        static::deleting(function (self $job) {
            $userIds = $job->assigneeIds();
            $job->announceChange(fn () => $userIds);
        });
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

    // Checklist items, time, materials and photos mark their job changed when saved. Each one
    // loaded through the job already has it (chaperone), so that takes no extra query.

    /** @return HasMany<ChecklistItem, $this> */
    public function checklistItems(): HasMany
    {
        return $this->hasMany(ChecklistItem::class)->chaperone('workOrder')->orderBy('position');
    }

    /** @return BelongsTo<Company, $this> */
    public function company(): BelongsTo
    {
        return $this->belongsTo(Company::class);
    }

    /** @return HasMany<TimeEntry, $this> */
    public function timeEntries(): HasMany
    {
        return $this->hasMany(TimeEntry::class)->chaperone('workOrder')->orderBy('started_at');
    }

    /**
     * The job's final invoice; once one is cancelled, the job can have a new one. Down payment
     * invoices come on top.
     *
     * @return HasOne<Invoice, $this>
     */
    public function invoice(): HasOne
    {
        return $this->hasOne(Invoice::class)->where('status', '!=', InvoiceStatus::Cancelled)->where('partial', false);
    }

    /**
     * Every invoice of the job, cancelled ones included: they keep the job and its customer.
     *
     * @return HasMany<Invoice, $this>
     */
    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class);
    }

    /** @return HasOne<Quote, $this> */
    public function quote(): HasOne
    {
        return $this->hasOne(Quote::class);
    }

    /** @return HasMany<Material, $this> */
    public function materials(): HasMany
    {
        return $this->hasMany(Material::class)->chaperone('workOrder')->orderBy('created_at')->orderBy('id');
    }

    /** @return HasMany<JobPhoto, $this> */
    public function photos(): HasMany
    {
        return $this->hasMany(JobPhoto::class)->chaperone('workOrder')->orderBy('taken_at');
    }

    /** @return list<int> */
    public function assigneeIds(): array
    {
        /** @var list<int> $ids User IDs are integers. */
        $ids = $this->assignees()->pluck('users.id')->values()->all();

        return $ids;
    }

    /**
     * Sends `jobs.changed` after the response. A later call for the same job replaces an
     * earlier one. Live updates are a convenience: if they can't go out, the request still works.
     *
     * @param  Closure(): list<int>  $userIds  The assigned workers, when it's sent
     */
    public function announceChange(Closure $userIds): void
    {
        defer(
            fn () => rescue(fn () => JobsChanged::dispatch($this->company_id, $userIds(), $this->id)),
            "job-changed-{$this->id}",
        );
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
    public const DETAILS = ['customer', 'site', 'assignees', 'checklistItems', 'timeEntries.user', 'materials.user', 'photos.user'];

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
