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
}
