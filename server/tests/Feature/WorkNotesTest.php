<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;

function notesJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('lets an assigned worker write what was done', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker, [$worker->id]);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => "  Replaced the fuse board.\nTested every circuit.  ", 'changed_at' => '2026-12-14T08:30:00Z'])
        ->assertOk()
        ->assertJsonPath('applied', true)
        ->assertJsonPath('data.work_notes', "Replaced the fuse board.\nTested every circuit.");

    expect($job->fresh()->work_notes_changed_at->toIso8601ZuluString())->toBe('2026-12-14T08:30:00Z');
});

it('keeps the later text when an older one arrives from a device', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker, [$worker->id]);
    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Second version', 'changed_at' => '2026-12-14T08:50:00Z']);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'First version', 'changed_at' => '2026-12-14T08:00:00Z'])
        ->assertOk()
        ->assertJsonPath('applied', false)
        ->assertJsonPath('data.work_notes', 'Second version');
});

it('counts a device clock running ahead as now', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker, [$worker->id]);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Done', 'changed_at' => '2027-01-01T00:00:00Z']);

    expect($job->fresh()->work_notes_changed_at->toIso8601ZuluString())->toBe('2026-12-14T09:00:00Z');
});

it('clears the text when it is emptied', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker, [$worker->id]);
    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Done', 'changed_at' => '2026-12-14T08:00:00Z']);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => '  ', 'changed_at' => '2026-12-14T08:10:00Z'])
        ->assertJsonPath('data.work_notes', null);
});

it('lets the office correct the text', function () {
    $office = member(Role::Office);
    $job = notesJob($office);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Corrected', 'changed_at' => '2026-12-14T08:00:00Z'])
        ->assertJsonPath('data.work_notes', 'Corrected');
});

it('hides jobs a worker is not assigned to', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Done', 'changed_at' => '2026-12-14T08:00:00Z'])
        ->assertNotFound();
});

it('hides jobs of another company', function () {
    $job = notesJob(User::factory()->role(Role::Owner)->create());
    member(Role::Owner);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Done', 'changed_at' => '2026-12-14T08:00:00Z'])
        ->assertNotFound();
});

it('rejects text without a time or longer than 10,000 characters', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker, [$worker->id]);

    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => str_repeat('a', 10001)])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['work_notes', 'changed_at']);
});

it('puts the text in the job report', function () {
    $worker = member(Role::Worker);
    $job = notesJob($worker, [$worker->id]);
    $this->putJson("/api/jobs/{$job->id}/work-notes", ['work_notes' => 'Replaced the fuse board.', 'changed_at' => '2026-12-14T08:00:00Z']);

    $pdf = $this->get("/api/jobs/{$job->id}/report?locale=de")->assertOk()->getContent();

    expect(pdfText($pdf))->toContain('Ausgeführte Arbeiten')->toContain('Replaced the fuse board.');
});
