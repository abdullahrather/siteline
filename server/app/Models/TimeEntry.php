<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Time someone worked on a job. Without an end, the timer is still running.
 *
 * @property string $work_order_id
 * @property int $user_id
 * @property CarbonImmutable $started_at
 * @property CarbonImmutable|null $ended_at
 * @property-read User $user
 * @property-read WorkOrder $workOrder
 */
class TimeEntry extends Model
{
    use HasUuids;

    /**
     * A new or changed entry is a change to the job, for syncing devices.
     *
     * @var list<string>
     */
    protected $touches = ['workOrder'];

    protected function casts(): array
    {
        return [
            'started_at' => 'immutable_datetime',
            'ended_at' => 'immutable_datetime',
        ];
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** @return BelongsTo<WorkOrder, $this> */
    public function workOrder(): BelongsTo
    {
        return $this->belongsTo(WorkOrder::class);
    }
}
