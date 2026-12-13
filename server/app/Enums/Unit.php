<?php

namespace App\Enums;

/** How material and work are counted. */
enum Unit: string
{
    case Piece = 'piece';
    case Metre = 'metre';
    case SquareMetre = 'square_metre';
    case CubicMetre = 'cubic_metre';
    case Kilogram = 'kilogram';
    case Litre = 'litre';
    /** For work on invoices, not for material. */
    case Hour = 'hour';

    /** The UN/ECE Recommendation 20 code that e-invoices use. */
    public function code(): string
    {
        return match ($this) {
            self::Piece => 'H87',
            self::Metre => 'MTR',
            self::SquareMetre => 'MTK',
            self::CubicMetre => 'MTQ',
            self::Kilogram => 'KGM',
            self::Litre => 'LTR',
            self::Hour => 'HUR',
        };
    }
}
