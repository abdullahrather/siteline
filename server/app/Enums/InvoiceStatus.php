<?php

namespace App\Enums;

/**
 * A draft can still change. Once issued, an invoice has its number and stays as it is; a
 * mistake is put right by cancelling it with a credit note.
 */
enum InvoiceStatus: string
{
    case Draft = 'draft';
    case Issued = 'issued';
    case Paid = 'paid';
    case Cancelled = 'cancelled';
}
