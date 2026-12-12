<?php

namespace App\Policies;

use App\Enums\Role;
use App\Models\Company;
use App\Models\User;

/** Owners and the office see the billing details; only owners change them. */
class CompanyPolicy
{
    public function view(User $user, Company $company): bool
    {
        return $user->company_id === $company->id && $user->role->managesWork();
    }

    public function update(User $user, Company $company): bool
    {
        return $user->company_id === $company->id && $user->role === Role::Owner;
    }
}
