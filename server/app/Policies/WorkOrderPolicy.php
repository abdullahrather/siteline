<?php

namespace App\Policies;

use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Auth\Access\Response;

/** Everyone sees jobs; workers only the jobs they're assigned to. Owners and the office change them. */
class WorkOrderPolicy
{
    use CompanyScoped;

    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, WorkOrder $job): Response
    {
        if (! $this->sameCompany($user, $job)) {
            return Response::denyAsNotFound();
        }
        if (! $user->role->managesWork() && ! $job->assignees()->whereKey($user->id)->exists()) {
            return Response::denyAsNotFound();
        }

        return Response::allow();
    }

    public function create(User $user): bool
    {
        return $user->role->managesWork();
    }

    public function update(User $user, WorkOrder $job): Response
    {
        return $this->manage($user, $job);
    }

    public function delete(User $user, WorkOrder $job): Response
    {
        return $this->manage($user, $job);
    }
}
