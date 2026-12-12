<?php

namespace App\Models;

use App\Enums\Unit;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Material used on a job, such as cable or sockets, as recorded on site. Prices come later,
 * on the invoice.
 *
 * @property string $work_order_id
 * @property int $user_id
 * @property string $description
 * @property string $quantity
 * @property Unit $unit
 * @property CarbonImmutable $created_at
 * @property-read User $user
 * @property-read WorkOrder $workOrder
 */
class Material extends Model
{
    use HasUuids;

    /**
     * A new or changed material is a change to the job, for syncing devices.
     *
     * @var list<string>
     */
    protected $touches = ['workOrder'];

    protected function casts(): array
    {
        return [
            'quantity' => 'decimal:3',
            'unit' => Unit::class,
            'created_at' => 'immutable_datetime',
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
