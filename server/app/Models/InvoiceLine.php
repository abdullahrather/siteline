<?php

namespace App\Models;

use App\Enums\Unit;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use RoundingMode;

/**
 * @property int $position
 * @property string $description
 * @property numeric-string $quantity
 * @property Unit $unit
 * @property numeric-string $unit_price
 * @property numeric-string $vat_rate
 */
#[Fillable(['position', 'description', 'quantity', 'unit', 'unit_price', 'vat_rate'])]
class InvoiceLine extends Model
{
    public $timestamps = false;

    protected function casts(): array
    {
        return [
            'quantity' => 'decimal:3',
            'unit' => Unit::class,
            'unit_price' => 'decimal:2',
            'vat_rate' => 'decimal:2',
        ];
    }

    /**
     * Quantity times unit price, rounded to the cent.
     *
     * @return numeric-string
     */
    public function net(): string
    {
        return bcround(bcmul($this->quantity, $this->unit_price, 5), 2, RoundingMode::HalfAwayFromZero);
    }

    /** @return BelongsTo<Invoice, $this> */
    public function invoice(): BelongsTo
    {
        return $this->belongsTo(Invoice::class);
    }
}
