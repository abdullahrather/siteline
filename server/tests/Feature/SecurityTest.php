<?php

use App\Enums\Role;
use App\Models\User;

it('tells browsers not to sniff, frame or pass on the address', function () {
    member(Role::Office);

    $this->getJson('/api/me')
        ->assertHeader('X-Content-Type-Options', 'nosniff')
        ->assertHeader('X-Frame-Options', 'DENY')
        ->assertHeader('Referrer-Policy', 'no-referrer')
        ->assertHeaderMissing('Strict-Transport-Security');
    $this->get('/up')->assertHeader('X-Content-Type-Options', 'nosniff');
});

it('keeps browsers on HTTPS once they used it', function () {
    member(Role::Office);

    $this->getJson('https://localhost/api/me')->assertHeader('Strict-Transport-Security', 'max-age=31536000');
});

it('lets each person make 300 requests a minute', function () {
    $user = member(Role::Office);

    foreach (range(1, 300) as $request) {
        $this->getJson('/api/me')->assertOk();
    }
    $this->getJson('/api/me')->assertTooManyRequests();

    // Someone else isn't held up.
    $this->actingAs(User::factory()->role(Role::Worker)->for($user->company)->create())
        ->getJson('/api/me')->assertOk();
});

it('signs out devices unused for 90 days', function () {
    $user = User::factory()->create();
    $stale = $user->createToken('Lost phone');
    $stale->accessToken->forceFill(['created_at' => now()->subDays(200), 'last_used_at' => now()->subDays(91)])->save();
    $never = $user->createToken('Never used');
    $never->accessToken->forceFill(['created_at' => now()->subDays(91)])->save();
    $recent = $user->createToken('Tablet');
    $recent->accessToken->forceFill(['created_at' => now()->subDays(200), 'last_used_at' => now()->subDays(89)])->save();
    $user->createToken('New phone');

    $this->artisan('siteline:prune-tokens')->expectsOutput('Signed out 2 unused devices.')->assertSuccessful();

    expect($user->tokens()->pluck('name')->sort()->values()->all())->toBe(['New phone', 'Tablet']);
});
