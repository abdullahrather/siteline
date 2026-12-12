<?php

use App\Models\User;
use Illuminate\Support\Facades\Broadcast;

// A person's own channel: changes to their jobs and their notifications.
Broadcast::channel('App.Models.User.{id}', fn (User $user, int $id) => $user->id === $id);

// Changes to any of the company's jobs, for the people who plan them.
Broadcast::channel('company.{id}', fn (User $user, string $id) => $user->company_id === $id && $user->role->managesWork());
