<?php

namespace App\Policies;

use App\Models\Customer;
use App\Models\User;
use Illuminate\Auth\Access\Response;

/** Owners and the office work with customers. Workers see them only through their jobs. */
class CustomerPolicy
{
    use CompanyScoped;

    public function viewAny(User $user): bool
    {
        return $user->role->managesWork();
    }

    public function view(User $user, Customer $customer): Response
    {
        return $this->manage($user, $customer);
    }

    public function create(User $user): bool
    {
        return $user->role->managesWork();
    }

    public function update(User $user, Customer $customer): Response
    {
        return $this->manage($user, $customer);
    }

    public function delete(User $user, Customer $customer): Response
    {
        return $this->manage($user, $customer);
    }
}
