<?php

namespace App\Enums;

/**
 * How an invoice deals with VAT. Standard: the line rates apply. Reverse charge (§ 13b UStG):
 * the customer, a business, owes the VAT, so the invoice has none, says so and names both VAT
 * IDs; common for building work for other building firms. Small business (§ 19 UStG): the
 * company charges no VAT at all.
 */
enum VatTreatment: string
{
    case Standard = 'standard';
    case ReverseCharge = 'reverse_charge';
    case SmallBusiness = 'small_business';

    /** The EN 16931 VAT category of every line, or null when it comes from each line's rate. */
    public function category(): ?string
    {
        return match ($this) {
            self::Standard => null,
            self::ReverseCharge => 'AE',
            self::SmallBusiness => 'E',
        };
    }
}
