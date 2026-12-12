<?php

namespace App\Enums;

/** How material is counted. */
enum Unit: string
{
    case Piece = 'piece';
    case Metre = 'metre';
    case SquareMetre = 'square_metre';
    case CubicMetre = 'cubic_metre';
    case Kilogram = 'kilogram';
    case Litre = 'litre';
}
