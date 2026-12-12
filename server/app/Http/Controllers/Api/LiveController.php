<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;

/**
 * How the app connects for live updates: a Pusher-protocol WebSocket (Reverb) on the API's host.
 * Private channels are signed at POST /api/broadcasting/auth.
 */
class LiveController extends Controller
{
    public function __invoke(): JsonResponse
    {
        // Read from .env, so the port comes as text.
        $port = config('reverb.apps.apps.0.options.port');

        return response()->json([
            'key' => config()->string('reverb.apps.apps.0.key'),
            'port' => is_numeric($port) ? (int) $port : 443,
            /** @var 'http'|'https' */
            'scheme' => config()->string('reverb.apps.apps.0.options.scheme'),
        ]);
    }
}
