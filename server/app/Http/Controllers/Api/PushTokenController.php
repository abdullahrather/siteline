<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PushToken;
use App\Models\User;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Laravel\Sanctum\PersonalAccessToken;

/** Devices that get push notifications. */
class PushTokenController extends Controller
{
    /**
     * Registers this device for push notifications, or updates it. A device that was signed in
     * as someone else before now belongs to the person signed in. Signing out removes it.
     */
    public function store(Request $request, #[CurrentUser] User $user): Response
    {
        $request->validate([
            'token' => ['required', 'string', 'max:1024'],
            'platform' => ['required', 'in:android,web'],
            'locale' => ['required', 'in:en,de'],
        ]);
        PushToken::query()->updateOrCreate(['token' => $request->string('token')->toString()], [
            'user_id' => $user->id,
            'personal_access_token_id' => PersonalAccessToken::findToken((string) $request->bearerToken())?->id,
            'platform' => $request->string('platform')->toString(),
            'locale' => $request->string('locale')->toString(),
        ]);

        return response()->noContent();
    }
}
