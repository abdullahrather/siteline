<?php

namespace App\Enums;

/** A draft can still change. Sent, it has its number and waits for the customer's answer. */
enum QuoteStatus: string
{
    case Draft = 'draft';
    case Sent = 'sent';
    case Accepted = 'accepted';
    case Declined = 'declined';
}
