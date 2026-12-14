<?php

use App\Enums\Role;
use App\Models\Company;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;

/** A job in the given company. */
function job(Company $company, array $attributes = []): WorkOrder
{
    return WorkOrder::factory()
        ->for(Site::factory()->for(Customer::factory()->for($company)))
        ->create($attributes);
}

/** A valid job payload for a site in the given company. */
function jobPayload(Company $company, array $overrides = []): array
{
    $site = Site::factory()->for(Customer::factory()->for($company))->create();

    return [
        'customer_id' => $site->customer_id,
        'site_id' => $site->id,
        'title' => 'Replace fuse board',
        'description' => null,
        'status' => 'planned',
        'starts_at' => '2026-12-14T08:00:00+01:00',
        'ends_at' => '2026-12-14T12:00:00+01:00',
        'assignee_ids' => [],
        ...$overrides,
    ];
}

it('lists jobs by start time, undated last', function () {
    $office = member(Role::Office);
    job($office->company, ['title' => 'Undated', 'starts_at' => null, 'ends_at' => null]);
    job($office->company, ['title' => 'Later', 'starts_at' => '2026-12-15 09:00']);
    job($office->company, ['title' => 'Sooner', 'starts_at' => '2026-12-14 09:00']);
    WorkOrder::factory()->create(['title' => 'Another company\'s job']);

    $this->getJson('/api/jobs')->assertOk()->assertJsonPath('data.*.title', ['Sooner', 'Later', 'Undated']);
});

it('filters jobs by dates, status, customer and assignee', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $monday = job($office->company, ['title' => 'Monday', 'starts_at' => '2026-12-14 09:00']);
    $friday = job($office->company, ['title' => 'Friday', 'starts_at' => '2026-12-18 09:00', 'status' => 'done']);
    $friday->assignees()->attach($worker);

    $this->getJson('/api/jobs?from=2026-12-14&to=2026-12-15')->assertJsonPath('data.*.title', ['Monday']);
    $this->getJson('/api/jobs?status=done')->assertJsonPath('data.*.title', ['Friday']);
    $this->getJson("/api/jobs?customer_id={$monday->customer_id}")->assertJsonPath('data.*.title', ['Monday']);
    $this->getJson("/api/jobs?assignee_id={$worker->id}")->assertJsonPath('data.*.title', ['Friday']);
    $this->getJson('/api/jobs?status=lost&from=2026-12-15&to=2026-12-14')
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['status', 'to']);
});

it('lists the jobs that have no date yet', function () {
    $office = member(Role::Office);
    job($office->company, ['title' => 'From a quote', 'starts_at' => null, 'ends_at' => null]);
    job($office->company, ['title' => 'Monday', 'starts_at' => '2026-12-14 09:00']);

    $this->getJson('/api/jobs?unscheduled=true')->assertOk()->assertJsonPath('data.*.title', ['From a quote']);
});

it('shows workers only the jobs they are assigned to', function () {
    $worker = member(Role::Worker);
    $mine = job($worker->company, ['title' => 'Mine']);
    $mine->assignees()->attach($worker);
    $other = job($worker->company, ['title' => 'Someone else\'s']);

    $this->getJson('/api/jobs')->assertJsonPath('data.*.title', ['Mine']);
    $this->getJson("/api/jobs/{$mine->id}")->assertOk()->assertJsonPath('data.assignees.0.id', $worker->id);
    $this->getJson("/api/jobs/{$other->id}")->assertNotFound();
});

it('keeps job changes away from workers', function () {
    $worker = member(Role::Worker);
    $job = job($worker->company);
    $job->assignees()->attach($worker);

    $this->postJson('/api/jobs', jobPayload($worker->company))->assertForbidden();
    $this->putJson("/api/jobs/{$job->id}", jobPayload($worker->company))->assertForbidden();
    $this->deleteJson("/api/jobs/{$job->id}")->assertForbidden();
});

it('creates a job with its assignees', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id, 'name' => 'Leo']);

    $this->postJson('/api/jobs', jobPayload($office->company, ['assignee_ids' => [$worker->id]]))
        ->assertCreated()
        ->assertJsonPath('data.title', 'Replace fuse board')
        ->assertJsonPath('data.status', 'planned')
        ->assertJsonPath('data.starts_at', '2026-12-14T07:00:00.000000Z')
        ->assertJsonPath('data.assignees', [['id' => $worker->id, 'name' => 'Leo']]);

    expect(WorkOrder::sole()->company_id)->toBe($office->company_id);
});

it('updates a job and replaces its assignees', function () {
    $office = member(Role::Office);
    [$first, $second] = User::factory()->count(2)->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = job($office->company);
    $job->assignees()->attach($first);

    $this->putJson("/api/jobs/{$job->id}", jobPayload($office->company, ['status' => 'in_progress', 'assignee_ids' => [$second->id]]))
        ->assertOk()
        ->assertJsonPath('data.status', 'in_progress')
        ->assertJsonPath('data.assignees.*.id', [$second->id]);
});

it('asks for a customer instead of failing without one', function () {
    $office = member(Role::Office);

    $this->postJson('/api/jobs', jobPayload($office->company, ['customer_id' => null]))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['customer_id', 'site_id']);
});

it('needs a site of the chosen customer', function () {
    $office = member(Role::Office);
    $otherSite = Site::factory()->for(Customer::factory()->for($office->company))->create();

    $this->postJson('/api/jobs', jobPayload($office->company, ['site_id' => $otherSite->id]))
        ->assertUnprocessable()
        ->assertJsonValidationErrors('site_id');
});

it('rejects customers, sites and assignees from another company', function () {
    $office = member(Role::Office);
    $theirSite = Site::factory()->create();
    $outsider = User::factory()->create();

    $this->postJson('/api/jobs', jobPayload($office->company, [
        'customer_id' => $theirSite->customer_id,
        'site_id' => $theirSite->id,
        'assignee_ids' => [$outsider->id],
    ]))->assertUnprocessable()->assertJsonValidationErrors(['customer_id', 'site_id', 'assignee_ids.0']);
});

it('checks job details', function () {
    $office = member(Role::Office);

    $this->postJson('/api/jobs', jobPayload($office->company, [
        'title' => '',
        'status' => 'lost',
        'ends_at' => '2026-12-13T08:00:00+01:00',
    ]))->assertUnprocessable()->assertJsonValidationErrors(['title', 'status', 'ends_at']);

    $payload = jobPayload($office->company);
    unset($payload['assignee_ids']);
    $this->postJson('/api/jobs', $payload)->assertJsonValidationErrors('assignee_ids');
});

it('deletes a job', function () {
    $office = member(Role::Office);
    $job = job($office->company);

    $this->deleteJson("/api/jobs/{$job->id}")->assertNoContent();
    expect(WorkOrder::count())->toBe(0);
});

it('answers not found for another company\'s job', function () {
    member(Role::Owner);
    $theirs = WorkOrder::factory()->create();

    $this->getJson("/api/jobs/{$theirs->id}")->assertNotFound();
    $this->deleteJson("/api/jobs/{$theirs->id}")->assertNotFound();
});
