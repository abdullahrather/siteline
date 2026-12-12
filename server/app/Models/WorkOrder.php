<?php

namespace App\Models;

use App\Enums\JobStatus;
use Carbon\CarbonImmutable;
use Database\Factories\WorkOrderFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

/**
 * A job: work for a customer at one of their sites, done by one or more team members.
 * Called a work order in code, because Laravel's queue already uses "jobs".
 *
 * @property JobStatus $status
 * @property CarbonImmutable|null $starts_at
 * @property CarbonImmutable|null $ends_at
 * @property-read Customer $customer
 * @property-read Site $site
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
        ];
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
