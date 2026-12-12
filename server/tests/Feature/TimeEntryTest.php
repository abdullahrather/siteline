<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\TimeEntry;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;

function timeJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('starts and stops a timer with the ID from the device', function () {
    $worker = member(Role::Worker);
    $job = timeJob($worker, [$worker->id]);
    $id = (string) Str::uuid();

    $this->putJson("/api/time-entries/{$id}", ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z'])
        ->assertOk()
        ->assertJsonPath('data.time_entries.0.id', $id)
        ->assertJsonPath('data.time_entries.0.user.id', $worker->id)
        ->assertJsonPath('data.time_entries.0.ended_at', null);

    $this->putJson("/api/time-entries/{$id}", ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z', 'ended_at' => '2026-12-14T08:45:00Z'])
        ->assertOk()
        ->assertJsonCount(1, 'data.time_entries');

    expect(TimeEntry::find($id)->ended_at->toIso8601ZuluString())->toBe('2026-12-14T08:45:00Z');
});

it('marks the job changed for syncing devices', function () {
    $worker = member(Role::Worker);
    $job = timeJob($worker, [$worker->id]);
    Carbon::setTestNow('2026-12-14 10:00:00');

    $this->putJson('/api/time-entries/'.Str::uuid(), ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z'])->assertOk();

    expect($job->fresh()->updated_at->toIso8601ZuluString())->toBe('2026-12-14T10:00:00Z');
});

it('rejects an end before the start', function () {
    $worker = member(Role::Worker);
    $job = timeJob($worker, [$worker->id]);

    $this->putJson('/api/time-entries/'.Str::uuid(), ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z', 'ended_at' => '2026-12-14T07:00:00Z'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('ended_at');
});

it('hides jobs a worker is not assigned to', function () {
    $worker = member(Role::Worker);
    $job = timeJob($worker);

    $this->putJson('/api/time-entries/'.Str::uuid(), ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z'])
        ->assertNotFound();
});

it('keeps other people\'s time entries out of reach', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = timeJob($office, [$worker->id]);
    $entry = TimeEntry::forceCreate(['id' => (string) Str::uuid(), 'work_order_id' => $job->id, 'user_id' => $worker->id, 'started_at' => '2026-12-14 08:00:00']);

    $this->putJson("/api/time-entries/{$entry->id}", ['job_id' => $job->id, 'started_at' => '2026-12-14T06:00:00Z'])->assertNotFound();
    $this->deleteJson("/api/time-entries/{$entry->id}")->assertNotFound();

    expect($entry->fresh()->started_at->toIso8601ZuluString())->toBe('2026-12-14T08:00:00Z');
});

it('keeps an entry on its job', function () {
    $worker = member(Role::Worker);
    $job = timeJob($worker, [$worker->id]);
    $other = timeJob($worker, [$worker->id]);
    $id = (string) Str::uuid();
    $this->putJson("/api/time-entries/{$id}", ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z']);

    $this->putJson("/api/time-entries/{$id}", ['job_id' => $other->id, 'started_at' => '2026-12-14T08:00:00Z'])->assertConflict();
});

it('deletes an own entry, and a second delete is fine', function () {
    $worker = member(Role::Worker);
    $job = timeJob($worker, [$worker->id]);
    $id = (string) Str::uuid();
    $this->putJson("/api/time-entries/{$id}", ['job_id' => $job->id, 'started_at' => '2026-12-14T08:00:00Z']);
    Carbon::setTestNow('2026-12-14 10:00:00');

    $this->deleteJson("/api/time-entries/{$id}")->assertNoContent();
    $this->deleteJson("/api/time-entries/{$id}")->assertNoContent();

    expect(TimeEntry::find($id))->toBeNull()
        ->and($job->fresh()->updated_at->toIso8601ZuluString())->toBe('2026-12-14T10:00:00Z');
});

it('answers not found for an ID that is not a UUID', function () {
    member(Role::Worker);

    $this->deleteJson('/api/time-entries/12')->assertNotFound();
});
