<?php

namespace App\Models\Concerns;

use App\Enums\Unit;
use RoundingMode;

/**
 * A line of a quote or invoice: a quantity at a net unit price, with a VAT rate.
 *
 * @property int $position
 * @property string $description
 * @property numeric-string $quantity
 * @property Unit $unit
 * @property numeric-string $unit_price
 * @property numeric-string $vat_rate
 */
trait IsDocumentLine
{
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
}
