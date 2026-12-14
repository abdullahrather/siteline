<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Resend, Postmark, AWS, and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'key' => env('POSTMARK_API_KEY'),
    ],

    'resend' => [
        'key' => env('RESEND_API_KEY'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

    // Nominatim, for finding sites on the map. Point it at your own server for heavy use.
    'geocoder' => [
        'url' => env('GEOCODER_URL', 'https://nominatim.openstreetmap.org'),
    ],

    // Firebase Cloud Messaging, for push notifications: the path of a service account key
    // (JSON) from the Firebase console. Without it, push is off.
    'fcm' => [
        'credentials' => env('FCM_CREDENTIALS'),
    ],

    // Who hears about problems with the server, such as an old backup (App\Operations\Alerts).
    'operations' => [
        'email' => env('OPERATIONS_EMAIL'),
    ],

    // Dictation: a speech-to-text server with an OpenAI-style API (a local speaches, or a hosted
    // one with its key) turns speech into text, and a model writes the work notes and materials
    // from it: a local Ollama, or Claude with your own API key. Without both, dictation is off.
    'dictation' => [
        'whisper_url' => env('DICTATION_WHISPER_URL'),
        'whisper_model' => env('DICTATION_WHISPER_MODEL', 'Systran/faster-whisper-small'),
        'whisper_key' => env('DICTATION_WHISPER_KEY'),
        'provider' => env('DICTATION_PROVIDER', 'ollama'),
        'ollama_url' => env('DICTATION_OLLAMA_URL'),
        'ollama_model' => env('DICTATION_OLLAMA_MODEL', 'qwen3.5:9b'),
        'anthropic_key' => env('DICTATION_ANTHROPIC_KEY'),
        'anthropic_model' => env('DICTATION_ANTHROPIC_MODEL', 'claude-opus-5-5'),
        'timeout' => (int) env('DICTATION_TIMEOUT', 120),
    ],

];
