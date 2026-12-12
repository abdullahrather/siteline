<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;

/** A job in the user's company starting at [start], assigned to [assignees]. */
function syncJob(User $user, string $start = '+1 day', array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()
        ->for(Site::factory()->for(Customer::factory()->for($user->company)))
        ->create(['starts_at' => now()->modify($start), 'ends_at' => now()->modify($start)->addHours(2)]);
    $job->assignees()->attach($assignees);

    return $job;
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('gives a worker their jobs from a week ago to a month ahead', function () {
    $worker = member(Role::Worker);
    $mine = syncJob($worker, '+1 day', [$worker->id]);
    $lastWeek = syncJob($worker, '-6 days', [$worker->id]);
    syncJob($worker, '-8 days', [$worker->id]);
    syncJob($worker, '+32 days', [$worker->id]);
    syncJob($worker, '+1 day');
    WorkOrder::factory()->create(['starts_at' => now()->addDay()]);

    $response = $this->getJson('/api/sync')->assertOk();

    expect($response->json('jobs.*.id'))->toEqualCanonicalizing([$mine->id, $lastWeek->id])
        ->and($response->json('job_ids'))->toEqualCanonicalizing([$mine->id, $lastWeek->id])
        ->and($response->json('cursor'))->toBe('2026-12-14T09:00:00.000000Z');
});

it('gives the office every job in the window', function () {
    $office = member(Role::Office);
    syncJob($office);
    syncJob($office, '+2 days');

    $this->getJson('/api/sync')->assertJsonCount(2, 'jobs')->assertJsonCount(2, 'job_ids');
});

it('sends only what changed since the cursor, but every job to keep', function () {
    $worker = member(Role::Worker);
    $unchanged = syncJob($worker, '+1 day', [$worker->id]);
    $edited = syncJob($worker, '+2 days', [$worker->id]);
    Carbon::setTestNow('2026-12-14 09:30:00');
    $cursor = $this->getJson('/api/sync')->json('cursor');

    Carbon::setTestNow('2026-12-14 10:00:00');
    $edited->update(['title' => 'Moved to the afternoon']);

    $response = $this->getJson('/api/sync?since='.urlencode($cursor));
    expect($response->json('jobs.*.title'))->toBe(['Moved to the afternoon'])
        ->and($response->json('job_ids'))->toEqualCanonicalizing([$unchanged->id, $edited->id]);
});

it('counts new assignees and edits to the customer or site as changes', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = syncJob($office);
    $cursor = $this->getJson('/api/sync')->json('cursor');

    Carbon::setTestNow('2026-12-14 10:00:00');
    $this->putJson("/api/jobs/{$job->id}", [
        'customer_id' => $job->customer_id,
        'site_id' => $job->site_id,
        'title' => $job->title,
        'status' => 'planned',
        'starts_at' => $job->starts_at?->toIso8601String(),
        'ends_at' => $job->ends_at?->toIso8601String(),
        'assignee_ids' => [$worker->id],
    ])->assertOk();
    $this->getJson('/api/sync?since='.urlencode($cursor))->assertJsonPath('jobs.0.assignees.0.id', $worker->id);

    Carbon::setTestNow('2026-12-14 11:00:00');
    $cursor = $this->getJson('/api/sync')->json('cursor');
    Carbon::setTestNow('2026-12-14 12:00:00');
    $this->putJson("/api/customers/{$job->customer_id}", ['name' => 'Renamed GmbH'])->assertOk();
    $this->getJson('/api/sync?since='.urlencode($cursor))->assertJsonPath('jobs.0.customer.name', 'Renamed GmbH');

    Carbon::setTestNow('2026-12-14 13:00:00');
    $cursor = $this->getJson('/api/sync')->json('cursor');
    Carbon::setTestNow('2026-12-14 14:00:00');
    $this->putJson("/api/sites/{$job->site_id}", [
        'street' => 'Neue Straße 1', 'postal_code' => '10115', 'city' => 'Berlin', 'country' => 'DE',
    ])->assertOk();
    $this->getJson('/api/sync?since='.urlencode($cursor))->assertJsonPath('jobs.0.site.street', 'Neue Straße 1');
});

it('drops jobs a worker no longer has from the ones to keep', function () {
    $worker = member(Role::Worker);
    $kept = syncJob($worker, '+1 day', [$worker->id]);
    $reassigned = syncJob($worker, '+2 days', [$worker->id]);
    $deleted = syncJob($worker, '+3 days', [$worker->id]);

    $reassigned->assignees()->detach($worker);
    $deleted->delete();

    $this->getJson('/api/sync')->assertJsonPath('job_ids', [$kept->id]);
});

it('needs a valid since', function () {
    member(Role::Worker);

    $this->getJson('/api/sync?since=yesterday-ish')->assertJsonValidationErrors('since');
});
