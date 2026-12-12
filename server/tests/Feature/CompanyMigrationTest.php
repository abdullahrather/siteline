<?php

use App\Enums\Role;
use App\Models\User;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;

it('moves users from before companies into a company of their own, as owners', function () {
    // Roll back to just before companies arrived.
    $since = collect(glob(database_path('migrations/*.php')))
        ->filter(fn (string $file) => basename($file) >= '2026_12_12_100000')
        ->count();
    Artisan::call('migrate:rollback', ['--step' => $since]);
    DB::table('users')->insert(['name' => 'Early user', 'email' => 'early@example.com', 'password' => 'x']);

    Artisan::call('migrate');

    $user = User::where('email', 'early@example.com')->sole();
    expect($user->role)->toBe(Role::Owner)
        ->and($user->company->name)->toBe('My company');
});
