<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;

function checklistJob(User $user, array $assignees = [], array $labels = ['Turn off water', 'Replace valve']): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);
    $job->replaceChecklist(array_map(fn ($label) => ['label' => $label], $labels));

    return $job;
}

function editPayload(WorkOrder $job, array $overrides = []): array
{
    return [
        'customer_id' => $job->site->customer_id,
        'site_id' => $job->site_id,
        'title' => $job->title,
        'description' => null,
        'status' => $job->status->value,
        'starts_at' => $job->starts_at?->toIso8601String(),
        'ends_at' => $job->ends_at?->toIso8601String(),
        'assignee_ids' => [],
        ...$overrides,
    ];
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('saves a checklist with a new job', function () {
    $office = member(Role::Office);

    $this->postJson('/api/jobs', jobPayload($office->company, [
        'checklist' => [['label' => 'Check pressure'], ['label' => 'Clean burner']],
    ]))
        ->assertCreated()
        ->assertJsonPath('data.checklist.0.label', 'Check pressure')
        ->assertJsonPath('data.checklist.1.label', 'Clean burner')
        ->assertJsonPath('data.checklist.1.done', false);
});

it('keeps ticked items when the office edits the checklist', function () {
    $office = member(Role::Office);
    $job = checklistJob($office);
    [$water, $valve] = $job->checklistItems->all();
    $water->forceFill(['done' => true])->save();

    $this->putJson("/api/jobs/{$job->id}", editPayload($job, ['checklist' => [['label' => 'Test for leaks'], ['id' => $water->id, 'label' => 'Turn off the water']]]))
        ->assertOk()
        ->assertJsonCount(2, 'data.checklist')
        ->assertJsonPath('data.checklist.0.label', 'Test for leaks')
        ->assertJsonPath('data.checklist.1.id', $water->id)
        ->assertJsonPath('data.checklist.1.label', 'Turn off the water')
        ->assertJsonPath('data.checklist.1.done', true);

    expect($valve->fresh())->toBeNull();
});

it('keeps the checklist when an update leaves it out', function () {
    $office = member(Role::Office);
    $job = checklistJob($office);

    $this->putJson("/api/jobs/{$job->id}", editPayload($job, ['title' => 'Renamed']))->assertOk()->assertJsonCount(2, 'data.checklist');
});

it('marks the job changed when an item is only removed', function () {
    $office = member(Role::Office);
    $job = checklistJob($office);
    $water = $job->checklistItems->first();
    Carbon::setTestNow('2026-12-14 10:00:00');

    $this->putJson("/api/jobs/{$job->id}", editPayload($job, ['checklist' => [['id' => $water->id, 'label' => $water->label]]]))->assertOk();

    expect($job->fresh()->updated_at->toIso8601ZuluString())->toBe('2026-12-14T10:00:00Z');
});

it('lets an assigned worker tick an item off', function () {
    $worker = member(Role::Worker);
    $job = checklistJob($worker, [$worker->id]);
    $item = $job->checklistItems->first();

    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => true, 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertOk()
        ->assertJsonPath('applied', true)
        ->assertJsonPath('data.checklist.0.done', true);

    expect($item->fresh()->done_by)->toBe($worker->id);
});

it('keeps the later tick when an older one arrives from a device', function () {
    $worker = member(Role::Worker);
    $job = checklistJob($worker, [$worker->id]);
    $item = $job->checklistItems->first();
    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => false, 'changed_at' => '2026-12-14T08:50:00Z']);

    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => true, 'changed_at' => '2026-12-14T08:00:00Z'])
        ->assertOk()
        ->assertJsonPath('applied', false)
        ->assertJsonPath('data.checklist.0.done', false);
});

it('counts a device clock running ahead as now when ticking', function () {
    $worker = member(Role::Worker);
    $job = checklistJob($worker, [$worker->id]);
    $item = $job->checklistItems->first();

    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => true, 'changed_at' => '2026-12-14T12:00:00Z']);

    expect($item->fresh()->done_changed_at->toIso8601ZuluString())->toBe('2026-12-14T09:00:00Z');
});

it('hides items of jobs a worker is not assigned to', function () {
    $worker = member(Role::Worker);
    $item = checklistJob($worker)->checklistItems->first();

    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => true, 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertNotFound();
});

it('hides items of another company', function () {
    $other = User::factory()->role(Role::Owner)->create();
    $item = checklistJob($other)->checklistItems->first();
    member(Role::Owner);

    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => true, 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertNotFound();
});

it('rejects a checklist item without a label', function () {
    $office = member(Role::Office);
    $job = checklistJob($office);

    $this->putJson("/api/jobs/{$job->id}", editPayload($job, ['checklist' => [['label' => '']]]))->assertUnprocessable()->assertJsonValidationErrors('checklist.0.label');
});
