<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\CompanyRequest;
use App\Http\Resources\CompanyDetailsResource;
use App\Models\User;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Support\Facades\Gate;

/** The signed-in person's company with its billing details, as quotes and invoices show them. */
class CompanyController extends Controller
{
    public function show(#[CurrentUser] User $user): CompanyDetailsResource
    {
        Gate::authorize('view', $user->company);

        return new CompanyDetailsResource($user->company);
    }

    public function update(CompanyRequest $request, #[CurrentUser] User $user): CompanyDetailsResource
    {
        Gate::authorize('update', $user->company);

        $user->company->update($request->validated());

        return new CompanyDetailsResource($user->company);
    }
}
