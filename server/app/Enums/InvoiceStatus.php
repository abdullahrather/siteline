<?php

namespace App\Enums;

/** A draft can still change. Once issued, an invoice has its number and stays as it is. */
enum InvoiceStatus: string
{
    case Draft = 'draft';
    case Issued = 'issued';
    case Paid = 'paid';
}
