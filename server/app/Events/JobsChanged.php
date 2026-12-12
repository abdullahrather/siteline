<?php

namespace App\Events;

use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * A job changed: the office's screens and the assigned workers' devices fetch it again.
 * Only the ID goes out; the data itself comes over the API, with its access rules.
 */
class JobsChanged implements ShouldBroadcastNow
{
    use Dispatchable;

    /** @param list<int> $userIds The workers assigned to the job. */
    public function __construct(
        public string $companyId,
        public array $userIds,
        public string $jobId,
    ) {}

    /** @return list<PrivateChannel> */
    public function broadcastOn(): array
    {
        return [
            new PrivateChannel("company.{$this->companyId}"),
            ...array_map(fn (int $id) => new PrivateChannel("App.Models.User.{$id}"), $this->userIds),
        ];
    }

    public function broadcastAs(): string
    {
        return 'jobs.changed';
    }

    /** @return array{job_id: string} */
    public function broadcastWith(): array
    {
        return ['job_id' => $this->jobId];
    }
}
