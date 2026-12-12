<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use App\Models\User;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;

/** The signed-in person's notifications. */
class NotificationController extends Controller
{
    /** The latest 50, newest first, and how many are unread in all. */
    public function index(#[CurrentUser] User $user): AnonymousResourceCollection
    {
        return NotificationResource::collection($user->notifications()->limit(50)->get())
            ->additional(['unread_count' => $user->unreadNotifications()->count()]);
    }

    public function read(#[CurrentUser] User $user, string $notification): Response
    {
        $user->unreadNotifications()->whereKey($notification)->update(['read_at' => now()]);

        return response()->noContent();
    }

    public function readAll(#[CurrentUser] User $user): Response
    {
        $user->unreadNotifications()->update(['read_at' => now()]);

        return response()->noContent();
    }
}
