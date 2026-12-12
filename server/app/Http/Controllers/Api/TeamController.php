<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class TeamController extends Controller
{
    /** Everyone in the company, for assigning jobs. Owners and the office only. */
    public function index(#[CurrentUser] User $user): AnonymousResourceCollection
    {
        abort_unless($user->role->managesWork(), 403);

        return UserResource::collection($user->company->users()->orderBy('name')->get());
    }
}
