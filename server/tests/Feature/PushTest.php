<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\PushToken;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Http\Client\Request;
use Illuminate\Http\Client\RequestException;
use Illuminate\Support\Facades\Exceptions;
use Illuminate\Support\Facades\Http;

/** Sets up a made-up Firebase service account; returns its public key. */
function fakeFirebaseAccount(): string
{
    $key = openssl_pkey_new(['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA]);
    openssl_pkey_export($key, $private);
    $path = tempnam(sys_get_temp_dir(), 'fcm');
    file_put_contents($path, json_encode([
        'type' => 'service_account',
        'project_id' => 'siteline-test',
        'client_email' => 'push@siteline-test.iam.gserviceaccount.com',
        'private_key' => $private,
        'token_uri' => 'https://oauth2.googleapis.com/token',
    ]));
    test()->beforeApplicationDestroyed(fn () => unlink($path));
    config(['services.fcm.credentials' => $path]);

    return openssl_pkey_get_details($key)['key'];
}

function pushJob(User $office): WorkOrder
{
    return WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($office->company)))->create([
        'title' => 'Replace fuse board',
        'starts_at' => '2026-12-14 08:00:00', // UTC: 09:00 in Berlin
        'ends_at' => '2026-12-14 10:00:00',
    ]);
}

function assignTo(WorkOrder $job, User $worker)
{
    return test()->putJson("/api/jobs/{$job->id}", [
        'customer_id' => $job->site->customer_id,
        'site_id' => $job->site_id,
        'title' => $job->title,
        'status' => 'planned',
        'starts_at' => $job->starts_at?->toIso8601String(),
        'ends_at' => $job->ends_at?->toIso8601String(),
        'assignee_ids' => [$worker->id],
    ])->assertOk();
}

function device(User $user, string $token, string $locale = 'en'): PushToken
{
    return PushToken::create(['user_id' => $user->id, 'token' => $token, 'platform' => 'android', 'locale' => $locale]);
}

/** @return list<Request> */
function fcmMessages(): array
{
    return Http::recorded(fn (Request $request) => str_contains($request->url(), 'fcm.googleapis.com'))
        ->map(fn ($pair) => $pair[0])->values()->all();
}

it('registers a device, which moves to whoever signs in on it next', function () {
    $leo = member(Role::Worker);
    $this->postJson('/api/push-tokens', ['token' => 'device-1', 'platform' => 'android', 'locale' => 'de'])->assertNoContent();
    expect(PushToken::sole())->user_id->toBe($leo->id)->locale->toBe('de');

    $aylin = member(Role::Worker, $leo->company);
    $this->postJson('/api/push-tokens', ['token' => 'device-1', 'platform' => 'android', 'locale' => 'en'])->assertNoContent();
    expect(PushToken::sole())->user_id->toBe($aylin->id)->locale->toBe('en');
});

it('only takes Android and web devices in a known language', function () {
    member(Role::Worker);

    $this->postJson('/api/push-tokens', ['token' => 'device-1', 'platform' => 'ios', 'locale' => 'fr'])
        ->assertUnprocessable()->assertJsonValidationErrors(['platform', 'locale']);
});

it('forgets the device when it signs out', function () {
    $leo = User::factory()->role(Role::Worker)->create();
    $other = $leo->createToken('laptop')->plainTextToken;
    $phone = $leo->createToken('phone')->plainTextToken;
    $this->withToken($phone)->postJson('/api/push-tokens', ['token' => 'phone', 'platform' => 'android', 'locale' => 'en'])->assertNoContent();
    $this->withToken($other)->postJson('/api/push-tokens', ['token' => 'laptop', 'platform' => 'web', 'locale' => 'en'])->assertNoContent();

    $this->withToken($phone)->postJson('/api/logout')->assertNoContent();

    expect(PushToken::pluck('token')->all())->toBe(['laptop']);
});

it('sends each device the notification in its own language', function () {
    $publicKey = fakeFirebaseAccount();
    Http::fake([
        'oauth2.googleapis.com/*' => Http::response(['access_token' => 'access-1', 'expires_in' => 3600]),
        'fcm.googleapis.com/*' => Http::response(['name' => 'projects/siteline-test/messages/1']),
    ]);
    $office = member(Role::Office);
    $office->update(['name' => 'Jonas Weber']);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    device($leo, 'phone', 'de');
    device($leo, 'browser', 'en');

    assignTo(pushJob($office), $leo);

    $messages = collect(fcmMessages())->keyBy(fn (Request $request) => $request['message']['token']);
    expect($messages)->toHaveCount(2)
        ->and($messages['phone']->url())->toBe('https://fcm.googleapis.com/v1/projects/siteline-test/messages:send')
        ->and($messages['phone']->header('Authorization'))->toBe(['Bearer access-1'])
        ->and($messages['phone']['message']['notification'])->toBe(['title' => 'Dir zugeteilt: Replace fuse board', 'body' => 'Beginnt Mo., 14. Dez 2026 09:00 · Jonas Weber'])
        ->and($messages['browser']['message']['notification'])->toBe(['title' => 'Assigned to you: Replace fuse board', 'body' => 'Starts Mon, Dec 14, 2026 9:00 AM · Jonas Weber'])
        ->and($messages['phone']['message']['data'])->toBe(['kind' => 'assigned', 'job_id' => WorkOrder::sole()->id]);

    // One sign-in for both, signed with the service account's key.
    $signIns = Http::recorded(fn (Request $request) => str_contains($request->url(), 'oauth2'));
    expect($signIns)->toHaveCount(1);
    [$header, $claims, $signature] = explode('.', $signIns->first()[0]['assertion']);
    $decode = fn (string $part) => base64_decode(strtr($part, '-_', '+/'));
    expect(json_decode($decode($claims), true))
        ->iss->toBe('push@siteline-test.iam.gserviceaccount.com')
        ->scope->toBe('https://www.googleapis.com/auth/firebase.messaging')
        ->aud->toBe('https://oauth2.googleapis.com/token')
        ->and(openssl_verify("{$header}.{$claims}", $decode($signature), $publicKey, OPENSSL_ALGO_SHA256))->toBe(1);
});

it('forgets a device Firebase no longer knows', function () {
    fakeFirebaseAccount();
    Http::fake([
        'oauth2.googleapis.com/*' => Http::response(['access_token' => 'access-1', 'expires_in' => 3600]),
        'fcm.googleapis.com/*' => Http::response(['error' => ['code' => 404, 'status' => 'NOT_FOUND', 'details' => [['errorCode' => 'UNREGISTERED']]]], 404),
    ]);
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    device($leo, 'old-phone');

    assignTo(pushJob($office), $leo);

    expect(PushToken::count())->toBe(0);
});

it('still reaches the other devices when one send fails', function () {
    fakeFirebaseAccount();
    Exceptions::fake();
    Http::fake([
        'oauth2.googleapis.com/*' => Http::response(['access_token' => 'access-1', 'expires_in' => 3600]),
        'fcm.googleapis.com/*' => Http::sequence()->push(['error' => ['code' => 500]], 500)->push(['name' => 'ok']),
    ]);
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    device($leo, 'phone');
    device($leo, 'browser');

    assignTo(pushJob($office), $leo);

    expect(fcmMessages())->toHaveCount(2)
        ->and(PushToken::count())->toBe(2)
        ->and($leo->notifications()->count())->toBe(1);
    Exceptions::assertReported(RequestException::class);
});

it('sends no push without a service account key', function () {
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    device($leo, 'phone');

    assignTo(pushJob($office), $leo);

    expect(fcmMessages())->toBeEmpty()
        ->and($leo->notifications()->count())->toBe(1);
});

it('sends a push to everyone a notification is for, also when it is for several people', function () {
    fakeFirebaseAccount();
    Http::fake([
        'oauth2.googleapis.com/*' => Http::response(['access_token' => 'access-1', 'expires_in' => 3600]),
        'fcm.googleapis.com/*' => Http::response(['name' => 'ok']),
    ]);
    $owner = member(Role::Owner);
    $office = User::factory()->role(Role::Office)->create(['company_id' => $owner->company_id]);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $owner->company_id]);
    device($owner, 'owner-phone');
    device($office, 'office-phone');
    $job = pushJob($owner);
    $job->assignees()->attach($leo);

    $this->actingAs($leo)->postJson("/api/jobs/{$job->id}/status", ['status' => 'done', 'changed_at' => now()->toIso8601String()])->assertOk();

    expect(collect(fcmMessages())->map(fn (Request $request) => $request['message']['token'])->sort()->values()->all())
        ->toBe(['office-phone', 'owner-phone']);
});
