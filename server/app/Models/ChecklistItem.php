<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * One thing to do on a job, ticked off on site.
 *
 * @property string $work_order_id
 * @property bool $done
 * @property int|null $done_by
 * @property CarbonImmutable|null $done_changed_at
 * @property-read WorkOrder $workOrder
 */
#[Fillable(['position', 'label'])]
class ChecklistItem extends Model   
{
    use HasUuids;

    /**
     * Ticking an item is a change to the job, for syncing devices.
     *
     * @var list<string>
     */
    protected $touches = ['workOrder'];

    protected function casts(): array
    {
        return [
            'done' => 'boolean',
            'done_changed_at' => 'immutable_datetime',
        ];
    }

    /** @return BelongsTo<WorkOrder, $this> */
    public function workOrder(): BelongsTo
    {
        return $this->belongsTo(WorkOrder::class);
    }
}
