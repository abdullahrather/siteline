<?php

use App\Enums\JobStatus;
use App\Enums\Role;
use App\Events\JobsChanged;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Facades\Broadcast;
use Illuminate\Support\Facades\Event;

function liveJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

it('tells the office and the assigned workers once that a job changed', function () {
    $worker = member(Role::Worker);
    $job = liveJob($worker, [$worker->id]);
    Event::fake([JobsChanged::class]);

    // Ticking an item saves the item and touches the job: one announcement.
    $job->replaceChecklist([['label' => 'Switch off mains']]);
    $item = $job->checklistItems()->first();
    $this->postJson("/api/checklist-items/{$item->id}/check", ['done' => true, 'changed_at' => now()->toIso8601String()])->assertOk();

    Event::assertDispatchedTimes(JobsChanged::class, 1);
    Event::assertDispatched(JobsChanged::class, function (JobsChanged $event) use ($job, $worker) {
        $channels = array_map(fn ($channel) => $channel->name, $event->broadcastOn());

        return $event->jobId === $job->id
            && $channels === ["private-company.{$job->company_id}", "private-App.Models.User.{$worker->id}"]
            && $event->broadcastWith() === ['job_id' => $job->id];
    });
});

it('tells the workers of a deleted job', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = liveJob($office, [$worker->id]);
    Event::fake([JobsChanged::class]);

    $this->deleteJson("/api/jobs/{$job->id}")->assertNoContent();

    Event::assertDispatched(JobsChanged::class, fn (JobsChanged $event) => $event->userIds === [$worker->id]);
});

it('signs channels only for the people they are meant for', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    // Tests broadcast nowhere; signing needs a real broadcaster, with the channel rules on it.
    config(['broadcasting.default' => 'reverb', 'broadcasting.connections.reverb.key' => 'key', 'broadcasting.connections.reverb.secret' => 'secret', 'broadcasting.connections.reverb.app_id' => '1']);
    Broadcast::forgetDrivers();
    require base_path('routes/channels.php');
    $auth = fn (string $channel) => $this->postJson('/api/broadcasting/auth', ['socket_id' => '1.2', 'channel_name' => $channel]);

    $auth("private-company.{$office->company_id}")->assertOk()->assertJsonStructure(['auth']);
    $auth("private-App.Models.User.{$office->id}")->assertOk();
    $auth("private-App.Models.User.{$worker->id}")->assertForbidden();

    $this->actingAs($worker);
    $auth("private-company.{$office->company_id}")->assertForbidden();
    $auth("private-App.Models.User.{$worker->id}")->assertOk();
});

it('says where to connect for live updates', function () {
    member(Role::Worker);
    // As read from .env: the port is text.
    config(['reverb.apps.apps.0.key' => 'app-key', 'reverb.apps.apps.0.options.port' => '8180', 'reverb.apps.apps.0.options.scheme' => 'http']);

    $this->getJson('/api/live')->assertOk()->assertExactJson(['key' => 'app-key', 'port' => 8180, 'scheme' => 'http']);
});

it('keeps working when live updates can\'t go out', function () {
    $office = member(Role::Office);
    $job = liveJob($office);
    Event::listen(JobsChanged::class, fn () => throw new RuntimeException('Reverb is down'));

    $this->putJson("/api/jobs/{$job->id}", [
        'customer_id' => $job->site->customer_id,
        'site_id' => $job->site_id,
        'title' => 'Still saved',
        'status' => JobStatus::Planned->value,
        'assignee_ids' => [],
    ])->assertOk();

    expect($job->fresh()->title)->toBe('Still saved');
});
