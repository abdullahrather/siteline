<?php

namespace App\Enums;

/** What a team member may do. Owners and the office run the business; workers do the jobs. */
enum Role: string
{
    case Owner = 'owner';
    case Office = 'office';
    case Worker = 'worker';

    /** Owners and the office manage customers, sites and jobs. */
    public function managesWork(): bool
    {
        return $this !== self::Worker;
    }
}
