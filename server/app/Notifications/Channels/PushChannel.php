<?php

namespace App\Notifications\Channels;

use App\Models\User;
use App\Notifications\JobNotification;
use App\Services\Fcm;
use Throwable;

/** Sends a notification to each of the person's devices, in the device's language. */
class PushChannel
{
    public function __construct(private Fcm $fcm) {}

    public function send(User $notifiable, JobNotification $notification): void
    {
        // Queried, not lazy-loaded: a notification for several people loads them together.
        foreach ($notifiable->pushTokens()->get() as $device) {
            ['title' => $title, 'body' => $body] = $notification->toPush($device->locale);
            try {
                if (! $this->fcm->send($device->token, $title, $body, $notification->pushData())) {
                    $device->delete();
                }
            } catch (Throwable $error) {
                report($error); // The other devices still get theirs.
            }
        }
    }
}
