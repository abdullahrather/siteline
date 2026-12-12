<?php

namespace App\Services;

use App\Enums\JobStatus;
use App\Models\User;
use App\Models\WorkOrder;
use App\Notifications\JobNotification;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Notification;

/**
 * Tells people about changes to jobs that concern them. Never the person who made the change,
 * and only after the response: a notification that can't go out mustn't fail the request.
 */
class JobNotifier
{
    /** @param array<string, array<mixed>> $changes From `sync()`: the IDs `attached` and `detached` */
    public function assignmentsChanged(WorkOrder $job, array $changes, ?User $by): void
    {
        $this->send(JobNotification::ASSIGNED, $job, $by, User::whereKey($changes['attached'] ?? [])->get());
        $this->send(JobNotification::UNASSIGNED, $job, $by, User::whereKey($changes['detached'] ?? [])->get());
    }

    /** Call after the job's status changed. */
    public function statusChanged(WorkOrder $job, ?User $by): void
    {
        match ($job->status) {
            JobStatus::Done => $this->send(JobNotification::FINISHED, $job, $by, $job->company->users->filter(
                fn (User $user) => $user->role->managesWork(),
            )),
            JobStatus::Cancelled => $this->send(JobNotification::CANCELLED, $job, $by, $job->assignees()->get()),
            default => null,
        };
    }

    /** @param Collection<int, User> $people */
    private function send(string $kind, WorkOrder $job, ?User $by, Collection $people): void
    {
        $people = $people->reject(fn (User $user) => $user->id === $by?->id);
        if ($people->isEmpty()) {
            return;
        }
        defer(fn () => rescue(fn () => Notification::send($people, new JobNotification($kind, $job, $by))));
    }
}
