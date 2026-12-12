<?php

use App\Models\User;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\PersonalAccessToken;

function signIn(array $overrides = []): TestResponse
{
    return test()->postJson('/api/login', [
        'email' => 'ana@example.com',
        'password' => 'secret-password',
        'device_name' => 'Pixel 9',
        ...$overrides,
    ]);
}

beforeEach(function () {
    $this->user = User::factory()->create([
        'name' => 'Ana Costa',
        'email' => 'ana@example.com',
        'password' => 'secret-password',
    ]);
});

it('signs in and returns a token named after the device', function () {
    signIn()
        ->assertOk()
        ->assertJsonPath('user.email', 'ana@example.com')
        ->assertJsonPath('user.name', 'Ana Costa')
        ->assertJsonPath('user.role', 'owner')
        ->assertJsonPath('user.company.id', $this->user->company_id)
        ->assertJsonMissingPath('user.password')
        ->assertJsonStructure(['token']);

    expect(PersonalAccessToken::sole()->name)->toBe('Pixel 9');
});

it('refuses a wrong password without saying whether the email exists', function () {
    $wrongPassword = signIn(['password' => 'nope'])->assertUnprocessable()->json('errors.email');
    $unknownEmail = signIn(['email' => 'nobody@example.com'])->assertUnprocessable()->json('errors.email');

    expect($wrongPassword)->toBe($unknownEmail);
    expect(PersonalAccessToken::count())->toBe(0);
});

it('needs an email, a password and a device name', function () {
    $this->postJson('/api/login', [])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['email', 'password', 'device_name']);
});

it('returns the signed-in user for a token', function () {
    $token = signIn()->json('token');

    $this->withToken($token)->getJson('/api/me')
        ->assertOk()
        ->assertJsonPath('user.email', 'ana@example.com');
});

it('refuses requests without a token', function () {
    $this->getJson('/api/me')->assertUnauthorized();
});

it('signs out only the device that asks', function () {
    $phone = signIn()->json('token');
    $laptop = signIn(['device_name' => 'Laptop'])->json('token');

    $this->withToken($phone)->postJson('/api/logout')->assertNoContent();

    expect(PersonalAccessToken::pluck('name')->all())->toBe(['Laptop']);
    app('auth')->forgetGuards();
    $this->withToken($laptop)->getJson('/api/me')->assertOk();
    app('auth')->forgetGuards();
    $this->withToken($phone)->getJson('/api/me')->assertUnauthorized();
});

it('slows down repeated sign-in attempts', function () {
    foreach (range(1, 5) as $attempt) {
        signIn(['password' => 'nope'])->assertUnprocessable();
    }

    signIn()->assertTooManyRequests();
});
