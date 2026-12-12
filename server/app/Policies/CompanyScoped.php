<?php

namespace App\Policies;

use App\Models\User;
use Illuminate\Auth\Access\Response;
use Illuminate\Database\Eloquent\Model;

/** Records of another company answer "not found", so nobody can probe which IDs exist. */
trait CompanyScoped
{
    private function sameCompany(User $user, Model $record): bool
    {
        return $record->getAttribute('company_id') === $user->company_id;
    }

    private function manage(User $user, Model $record): Response
    {
        if (! $this->sameCompany($user, $record)) {
            return Response::denyAsNotFound();
        }

        return $user->role->managesWork() ? Response::allow() : Response::deny();
    }
}
