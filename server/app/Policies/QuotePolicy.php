<?php

namespace App\Policies;

use App\Models\Quote;
use App\Models\User;
use Illuminate\Auth\Access\Response;

/** Quotes are for owners and the office. */
class QuotePolicy
{
    use CompanyScoped;

    public function viewAny(User $user): bool
    {
        return $user->role->managesWork();
    }

    public function create(User $user): bool
    {
        return $user->role->managesWork();
    }

    public function view(User $user, Quote $quote): Response
    {
        return $this->manage($user, $quote);
    }

    public function update(User $user, Quote $quote): Response
    {
        return $this->manage($user, $quote);
    }

    public function delete(User $user, Quote $quote): Response
    {
        return $this->manage($user, $quote);
    }
}
