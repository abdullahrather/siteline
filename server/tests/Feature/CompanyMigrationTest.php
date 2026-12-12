<?php

use App\Enums\Role;
use App\Models\User;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;

it('moves users from before companies into a company of their own, as owners', function () {
    Artisan::call('migrate:rollback', ['--step' => 3]);
    DB::table('users')->insert(['name' => 'Early user', 'email' => 'early@example.com', 'password' => 'x']);

    Artisan::call('migrate');

    $user = User::where('email', 'early@example.com')->sole();
    expect($user->role)->toBe(Role::Owner)
        ->and($user->company->name)->toBe('My company');
});
