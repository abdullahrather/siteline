<?php

use App\Enums\JobStatus;
use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;

function statusJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('lets an assigned worker start and finish a job', function () {
    $worker = member(Role::Worker);
    $job = statusJob($worker, [$worker->id]);

    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'in_progress', 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertOk()
        ->assertJsonPath('applied', true)
        ->assertJsonPath('data.status', 'in_progress');

    expect($job->fresh()->status_changed_at->toIso8601ZuluString())->toBe('2026-12-14T08:30:00Z');
});

it('keeps the later change when an older one arrives from a device', function () {
    $worker = member(Role::Worker);
    $job = statusJob($worker, [$worker->id]);
    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'done', 'changed_at' => '2026-12-14T08:50:00Z']);

    // Made earlier offline, sent after reconnecting.
    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'in_progress', 'changed_at' => '2026-12-14T08:00:00Z'])
        ->assertOk()
        ->assertJsonPath('applied', false)
        ->assertJsonPath('data.status', 'done');
});

it('lets an offline change win over an earlier change in the office', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = statusJob($office, [$worker->id]);

    Carbon::setTestNow('2026-12-14 08:00:00');
    $job->update(['status' => JobStatus::Cancelled]);
    Carbon::setTestNow('2026-12-14 09:00:00');

    $this->actingAs($worker)
        ->postJson("/api/jobs/{$job->id}/status", ['status' => 'done', 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertJsonPath('applied', true)
        ->assertJsonPath('data.status', 'done');
});

it('counts a device clock running ahead as now', function () {
    $worker = member(Role::Worker);
    $job = statusJob($worker, [$worker->id]);

    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'done', 'changed_at' => '2027-01-01T00:00:00Z']);

    expect($job->fresh()->status_changed_at->toIso8601ZuluString())->toBe('2026-12-14T09:00:00Z');
});

it('sends the same change twice without harm', function () {
    $worker = member(Role::Worker);
    $job = statusJob($worker, [$worker->id]);
    $change = ['status' => 'done', 'changed_at' => '2026-12-14T08:30:00Z'];

    $this->postJson("/api/jobs/{$job->id}/status", $change)->assertJsonPath('applied', true);
    $this->postJson("/api/jobs/{$job->id}/status", $change)->assertJsonPath('applied', false)->assertJsonPath('data.status', 'done');
});

it('keeps cancelling and other people\'s jobs away from workers', function () {
    $worker = member(Role::Worker);
    $mine = statusJob($worker, [$worker->id]);
    $notMine = statusJob($worker);
    $change = ['status' => 'done', 'changed_at' => '2026-12-14T08:30:00Z'];

    $this->postJson("/api/jobs/{$mine->id}/status", [...$change, 'status' => 'cancelled'])->assertForbidden();
    $this->postJson("/api/jobs/{$notMine->id}/status", $change)->assertNotFound();
    $this->postJson('/api/jobs/'.WorkOrder::factory()->create()->id.'/status', $change)->assertNotFound();
});

it('lets the office set any status', function () {
    $office = member(Role::Office);
    $job = statusJob($office);

    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'cancelled', 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertJsonPath('data.status', 'cancelled');
});

it('stamps status changes made in the office form', function () {
    $office = member(Role::Office);
    $job = statusJob($office);

    $job->update(['status' => JobStatus::InProgress]);

    expect($job->fresh()->status_changed_at->toIso8601ZuluString())->toBe('2026-12-14T09:00:00Z');
});

it('checks the status and time', function () {
    $worker = member(Role::Worker);
    $job = statusJob($worker, [$worker->id]);

    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'lost'])
        ->assertJsonValidationErrors(['status', 'changed_at']);
});
