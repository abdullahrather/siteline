<?php

namespace App\Notifications;

use App\Models\User;
use App\Models\WorkOrder;
use App\Notifications\Channels\PushChannel;
use App\Services\Fcm;
use Illuminate\Notifications\Messages\BroadcastMessage;
use Illuminate\Notifications\Notification;

/**
 * Something about a job that a person should know. The app words it in its own language,
 * from the kind and the job's details kept here.
 */
class JobNotification extends Notification
{
    public const ASSIGNED = 'assigned';

    public const UNASSIGNED = 'unassigned';

    public const CANCELLED = 'cancelled';

    public const FINISHED = 'finished';

    public function __construct(
        public string $kind,
        public WorkOrder $job,
        public ?User $by = null,
    ) {}

    /** @return list<string> */
    public function via(User $notifiable): array
    {
        return ['database', 'broadcast', ...(app(Fcm::class)->enabled() ? [PushChannel::class] : [])];
    }

    /** @return array{kind: string, job_id: string, job_title: string, starts_at: string|null, by: string|null} */
    public function toArray(User $notifiable): array
    {
        return [
            'kind' => $this->kind,
            'job_id' => $this->job->id,
            'job_title' => $this->job->title,
            'starts_at' => $this->job->starts_at?->toIso8601ZuluString(),
            'by' => $this->by?->name,
        ];
    }

    /** Sent straight away: the app only needs to know there's something new. */
    public function toBroadcast(User $notifiable): BroadcastMessage
    {
        return (new BroadcastMessage(['kind' => $this->kind, 'job_id' => $this->job->id]))->onConnection('sync');
    }

    /** The event's name on the person's channel. */
    public function broadcastAs(): string
    {
        return 'notification';
    }

    /**
     * The push notification's text in [$locale], with the job's start in the company's time.
     *
     * @return array{title: string, body: string}
     */
    public function toPush(string $locale): array
    {
        $starts = $this->job->starts_at?->setTimezone($this->job->company->timezone)->settings(['locale' => $locale])->isoFormat('llll');

        return [
            'title' => $this->text("notifications.{$this->kind}", ['job' => $this->job->title], $locale),
            'body' => implode(' · ', array_filter([
                $starts === null ? null : $this->text('notifications.starts', ['when' => $starts], $locale),
                $this->by?->name,
            ])),
        ];
    }

    /** @param array<string, string> $replace */
    private function text(string $key, array $replace, string $locale): string
    {
        $text = __($key, $replace, $locale);

        return is_string($text) ? $text : $key;
    }

    /**
     * What the app needs to open the job when the notification is tapped.
     *
     * @return array<string, string>
     */
    public function pushData(): array
    {
        return ['kind' => $this->kind, 'job_id' => $this->job->id];
    }
}
