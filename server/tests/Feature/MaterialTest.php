<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Material;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;

function materialJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('records material with the ID from the device, and corrects it', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker, [$worker->id]);
    $id = (string) Str::uuid();

    $this->putJson("/api/materials/{$id}", ['job_id' => $job->id, 'description' => ' Installation cable ', 'quantity' => 12.5, 'unit' => 'metre'])
        ->assertOk()
        ->assertJsonPath('data.materials.0.id', $id)
        ->assertJsonPath('data.materials.0.user.id', $worker->id)
        ->assertJsonPath('data.materials.0.description', 'Installation cable')
        ->assertJsonPath('data.materials.0.quantity', 12.5)
        ->assertJsonPath('data.materials.0.unit', 'metre');

    $this->putJson("/api/materials/{$id}", ['job_id' => $job->id, 'description' => 'Installation cable', 'quantity' => '14', 'unit' => 'metre'])
        ->assertOk()
        ->assertJsonCount(1, 'data.materials')
        ->assertJsonPath('data.materials.0.quantity', 14);

    expect(Material::find($id)->quantity)->toBe('14.000');
});

it('marks the job changed for syncing devices, also when material goes', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker, [$worker->id]);
    $id = (string) Str::uuid();
    Carbon::setTestNow('2026-12-14 10:00:00');
    $this->putJson("/api/materials/{$id}", ['job_id' => $job->id, 'description' => 'Socket', 'quantity' => 4, 'unit' => 'piece'])->assertOk();
    expect($job->fresh()->updated_at->toIso8601ZuluString())->toBe('2026-12-14T10:00:00Z');

    Carbon::setTestNow('2026-12-14 11:00:00');
    $this->deleteJson("/api/materials/{$id}")->assertNoContent();

    expect($job->fresh()->updated_at->toIso8601ZuluString())->toBe('2026-12-14T11:00:00Z');
});

it('checks the material', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker, [$worker->id]);

    $this->putJson('/api/materials/'.Str::uuid(), ['job_id' => $job->id, 'description' => '', 'quantity' => 0, 'unit' => 'bucket'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['description', 'quantity', 'unit']);
    $this->putJson('/api/materials/'.Str::uuid(), ['job_id' => $job->id, 'description' => 'Cable', 'quantity' => 1.2345, 'unit' => 'metre'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['quantity']);
});

it('answers not found for an ID that is not a UUID', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker, [$worker->id]);

    $this->putJson('/api/materials/not-a-uuid', ['job_id' => $job->id, 'description' => 'Cable', 'quantity' => 1, 'unit' => 'metre'])->assertNotFound();
    $this->deleteJson('/api/materials/not-a-uuid')->assertNotFound();
});

it('hides jobs a worker is not assigned to', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker);

    $this->putJson('/api/materials/'.Str::uuid(), ['job_id' => $job->id, 'description' => 'Cable', 'quantity' => 1, 'unit' => 'metre'])->assertNotFound();
    expect(Material::count())->toBe(0);
});

it('lets people change and delete only their own material', function () {
    $worker = member(Role::Worker);
    $colleague = User::factory()->role(Role::Worker)->create(['company_id' => $worker->company_id]);
    $job = materialJob($worker, [$worker->id, $colleague->id]);
    $theirs = $job->materials()->forceCreate(['user_id' => $colleague->id, 'description' => 'Socket', 'quantity' => 2, 'unit' => 'piece']);

    $this->putJson("/api/materials/{$theirs->id}", ['job_id' => $job->id, 'description' => 'Socket', 'quantity' => 9, 'unit' => 'piece'])->assertNotFound();
    $this->deleteJson("/api/materials/{$theirs->id}")->assertNotFound();

    expect($theirs->fresh()->quantity)->toBe('2.000');
});

it('keeps material on its job', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker, [$worker->id]);
    $other = materialJob($worker, [$worker->id]);
    $material = $job->materials()->forceCreate(['user_id' => $worker->id, 'description' => 'Socket', 'quantity' => 2, 'unit' => 'piece']);

    $this->putJson("/api/materials/{$material->id}", ['job_id' => $other->id, 'description' => 'Socket', 'quantity' => 2, 'unit' => 'piece'])->assertConflict();
});

it('deletes material that is gone already without complaint', function () {
    member(Role::Worker);

    $this->deleteJson('/api/materials/'.Str::uuid())->assertNoContent();
});

it('shows material in the sync, for devices', function () {
    $worker = member(Role::Worker);
    $job = materialJob($worker, [$worker->id]);
    $job->update(['starts_at' => '2026-12-15 08:00:00']);
    $job->materials()->forceCreate(['user_id' => $worker->id, 'description' => 'Junction box', 'quantity' => 2, 'unit' => 'piece']);

    $this->getJson('/api/sync')
        ->assertOk()
        ->assertJsonPath('jobs.0.materials.0.description', 'Junction box')
        ->assertJsonPath('jobs.0.materials.0.user.name', $worker->name);
});
