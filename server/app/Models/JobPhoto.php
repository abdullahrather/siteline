<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A photo taken on a job. The file is on the local disk, under the job's folder.
 *
 * @property string $work_order_id
 * @property int $user_id
 * @property string $path
 * @property CarbonImmutable $taken_at
 * @property-read User $user
 * @property-read WorkOrder $workOrder
 */
class JobPhoto extends Model
{
    use HasUuids;

    /**
     * A new or removed photo is a change to the job, for syncing devices.
     *
     * @var list<string>
     */
    protected $touches = ['workOrder'];

    protected function casts(): array
    {
        return [
            'taken_at' => 'immutable_datetime',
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
