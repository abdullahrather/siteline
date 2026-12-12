<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Facades\Storage;

function signatureJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

function sign(WorkOrder $job, array $overrides = [])
{
    return test()->post("/api/jobs/{$job->id}/signature", [
        'name' => 'Ines Wolf',
        'signed_at' => '2026-12-14T09:30:00+01:00',
        'signature' => fakeImage('signature.png'),
        ...$overrides,
    ], ['Accept' => 'application/json']);
}

beforeEach(fn () => Storage::fake('local'));

it('saves the customer\'s signature', function () {
    $worker = member(Role::Worker);
    $job = signatureJob($worker, [$worker->id]);

    sign($job)
        ->assertOk()
        ->assertJsonPath('data.signature.name', 'Ines Wolf')
        ->assertJsonPath('data.signature.signed_at', '2026-12-14T08:30:00.000000Z');

    $this->get("/api/jobs/{$job->id}/signature")->assertOk()->assertHeader('Content-Type', 'image/png');
});

it('has no signature until the customer signs', function () {
    $office = member(Role::Office);
    $job = signatureJob($office);

    $this->getJson("/api/jobs/{$job->id}")->assertJsonPath('data.signature', null);
    $this->getJson("/api/jobs/{$job->id}/signature")->assertNotFound();
});

it('replaces an earlier signature', function () {
    $worker = member(Role::Worker);
    $job = signatureJob($worker, [$worker->id]);
    sign($job);

    sign($job, ['name' => 'Peter Wolf'])->assertOk()->assertJsonPath('data.signature.name', 'Peter Wolf');
});

it('needs a name and a PNG', function () {
    $worker = member(Role::Worker);
    $job = signatureJob($worker, [$worker->id]);

    sign($job, ['name' => '', 'signature' => fakeImage('signature.jpg')])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['name', 'signature']);
});

it('hides jobs from workers not assigned to them', function () {
    $worker = member(Role::Worker);
    $job = signatureJob($worker);

    sign($job)->assertNotFound();
    $this->getJson("/api/jobs/{$job->id}/signature")->assertNotFound();
});
