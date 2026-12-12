<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use App\Notifications\JobNotification;
use Illuminate\Notifications\Events\BroadcastNotificationCreated;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Notification;

function noticeJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create(['title' => 'Replace fuse board']);
    $job->assignees()->attach($assignees);

    return $job;
}

function editJob(WorkOrder $job, array $overrides = []): array
{
    return [
        'customer_id' => $job->site->customer_id,
        'site_id' => $job->site_id,
        'title' => $job->title,
        'status' => $job->status->value,
        'starts_at' => $job->starts_at?->toIso8601String(),
        'ends_at' => $job->ends_at?->toIso8601String(),
        'assignee_ids' => $job->assignees()->pluck('users.id')->all(),
        ...$overrides,
    ];
}

it('tells workers they were put on or taken off a job', function () {
    Notification::fake();
    $office = member(Role::Office);
    [$leo, $aylin] = User::factory()->role(Role::Worker)->count(2)->create(['company_id' => $office->company_id]);
    $job = noticeJob($office, [$leo->id]);

    $this->putJson("/api/jobs/{$job->id}", editJob($job, ['assignee_ids' => [$aylin->id]]))->assertOk();

    Notification::assertSentTo($aylin, JobNotification::class, fn (JobNotification $notice) => $notice->kind === 'assigned' && $notice->by->is($office));
    Notification::assertSentTo($leo, JobNotification::class, fn (JobNotification $notice) => $notice->kind === 'unassigned');
    Notification::assertNotSentTo($office, JobNotification::class);
});

it('tells the assigned workers of a new job', function () {
    Notification::fake();
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $site = Site::factory()->for(Customer::factory()->for($office->company))->create();

    $this->postJson('/api/jobs', [
        'customer_id' => $site->customer_id, 'site_id' => $site->id, 'title' => 'New', 'status' => 'planned', 'assignee_ids' => [$leo->id],
    ])->assertCreated();

    Notification::assertSentTo($leo, JobNotification::class, fn (JobNotification $notice) => $notice->kind === 'assigned');
});

it('tells the office when a worker finishes a job', function () {
    Notification::fake();
    $owner = User::factory()->role(Role::Owner)->create();
    $office = User::factory()->role(Role::Office)->create(['company_id' => $owner->company_id]);
    $worker = member(Role::Worker, $owner->company);
    $other = User::factory()->role(Role::Worker)->create(['company_id' => $owner->company_id]);
    $job = noticeJob($worker, [$worker->id, $other->id]);

    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'done', 'changed_at' => now()->toIso8601String()])->assertOk();

    Notification::assertSentTo([$owner, $office], JobNotification::class, fn (JobNotification $notice) => $notice->kind === 'finished' && $notice->by->is($worker));
    Notification::assertNotSentTo([$worker, $other], JobNotification::class);
});

it('tells the workers when the office cancels their job', function () {
    Notification::fake();
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = noticeJob($office, [$leo->id]);

    $this->putJson("/api/jobs/{$job->id}", editJob($job, ['status' => 'cancelled']))->assertOk();

    Notification::assertSentTo($leo, JobNotification::class, fn (JobNotification $notice) => $notice->kind === 'cancelled');
});

it('says nothing when a change from a device lost to a later one', function () {
    Notification::fake();
    $worker = member(Role::Worker);
    $job = noticeJob($worker, [$worker->id]);
    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'in_progress', 'changed_at' => now()->toIso8601String()]);

    $this->postJson("/api/jobs/{$job->id}/status", ['status' => 'done', 'changed_at' => now()->subHour()->toIso8601String()])
        ->assertJsonPath('applied', false);

    Notification::assertNothingSent();
});

it('lists a person\'s notifications, newest first, and marks them read', function () {
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id, 'name' => 'Leo Brandt']);
    $job = noticeJob($office);
    $leo->notify(new JobNotification('assigned', $job, $office));
    $this->travel(1)->minutes();
    $leo->notify(new JobNotification('cancelled', $job, $office));
    $office->notify(new JobNotification('finished', $job, $leo));

    $this->actingAs($leo)->getJson('/api/notifications')
        ->assertOk()
        ->assertJsonCount(2, 'data')
        ->assertJsonPath('unread_count', 2)
        ->assertJsonPath('data.0.kind', 'cancelled')
        ->assertJsonPath('data.0.job_title', 'Replace fuse board')
        ->assertJsonPath('data.0.by', $office->name)
        ->assertJsonPath('data.0.read_at', null);

    $first = $leo->notifications()->first();
    $this->postJson("/api/notifications/{$first->id}/read")->assertNoContent();
    $this->getJson('/api/notifications')->assertJsonPath('unread_count', 1);

    // Someone else's notification stays unread.
    $this->postJson("/api/notifications/{$office->notifications()->first()->id}/read")->assertNoContent();
    expect($office->unreadNotifications()->count())->toBe(1);

    $this->postJson('/api/notifications/read')->assertNoContent();
    $this->getJson('/api/notifications')->assertJsonPath('unread_count', 0);
});

it('announces a notification on the person\'s own channel', function () {
    Event::fake([BroadcastNotificationCreated::class]);
    $office = member(Role::Office);
    $leo = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = noticeJob($office);

    $this->putJson("/api/jobs/{$job->id}", editJob($job, ['assignee_ids' => [$leo->id]]))->assertOk();

    Event::assertDispatched(BroadcastNotificationCreated::class, fn (BroadcastNotificationCreated $event) => $event->broadcastAs() === 'notification'
        && collect($event->broadcastOn())->map(fn ($channel) => $channel->name)->all() === ["private-App.Models.User.{$leo->id}"]
        && $event->broadcastWith()['kind'] === 'assigned');
});
