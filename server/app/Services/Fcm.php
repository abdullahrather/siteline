<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use RuntimeException;

/**
 * Sends push notifications through Firebase Cloud Messaging (HTTP v1), signing in with the
 * service account key set in `services.fcm.credentials`.
 */
class Fcm
{
    private const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

    /** @var array{project_id: string, client_email: string, private_key: string, token_uri: string}|false|null */
    private array|false|null $account = null;

    /** Push is on when the server has a service account key. */
    public function enabled(): bool
    {
        return $this->account() !== null;
    }

    /**
     * Sends a notification to one device. False when Firebase no longer knows the device's
     * token, as after the app was removed: then it can be forgotten.
     *
     * @param  array<string, string>  $data
     */
    public function send(string $token, string $title, string $body, array $data): bool
    {
        $account = $this->account() ?? throw new RuntimeException('Push notifications are not set up.');
        $response = Http::withToken($this->accessToken($account))
            ->post("https://fcm.googleapis.com/v1/projects/{$account['project_id']}/messages:send", [
                'message' => [
                    'token' => $token,
                    'notification' => ['title' => $title, 'body' => $body],
                    'data' => $data,
                    'android' => ['priority' => 'high'],
                ],
            ]);
        if ($response->notFound() || $response->json('error.details.0.errorCode') === 'UNREGISTERED') {
            return false;
        }
        $response->throw();

        return true;
    }

    /**
     * An OAuth access token for the service account, kept until shortly before it expires.
     *
     * @param  array{project_id: string, client_email: string, private_key: string, token_uri: string}  $account
     */
    private function accessToken(array $account): string
    {
        $key = 'fcm-access-token:'.$account['client_email'];
        $cached = Cache::get($key);
        if (is_string($cached)) {
            return $cached;
        }

        $now = time();
        $encode = fn (string $bytes) => rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=');
        $unsigned = $encode((string) json_encode(['alg' => 'RS256', 'typ' => 'JWT'])).'.'.$encode((string) json_encode([
            'iss' => $account['client_email'],
            'scope' => self::SCOPE,
            'aud' => $account['token_uri'],
            'iat' => $now,
            'exp' => $now + 3600,
        ]));
        if (! openssl_sign($unsigned, $signature, $account['private_key'], OPENSSL_ALGO_SHA256) || ! is_string($signature)) {
            throw new RuntimeException('The Firebase service account key could not sign.');
        }

        $response = Http::asForm()->post($account['token_uri'], [
            'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion' => $unsigned.'.'.$encode($signature),
        ])->throw();
        $token = $response->json('access_token');
        if (! is_string($token)) {
            throw new RuntimeException('Google sent no access token.');
        }
        $lifetime = $response->json('expires_in');
        Cache::put($key, $token, (is_int($lifetime) ? $lifetime : 3600) - 60);

        return $token;
    }

    /** @return array{project_id: string, client_email: string, private_key: string, token_uri: string}|null */
    private function account(): ?array
    {
        if ($this->account === null) {
            $path = config('services.fcm.credentials');
            $json = is_string($path) && $path !== '' && is_readable($path) ? json_decode((string) file_get_contents($path), true) : null;
            $this->account = is_array($json)
                && is_string($json['project_id'] ?? null)
                && is_string($json['client_email'] ?? null)
                && is_string($json['private_key'] ?? null)
                ? [
                    'project_id' => $json['project_id'],
                    'client_email' => $json['client_email'],
                    'private_key' => $json['private_key'],
                    'token_uri' => is_string($json['token_uri'] ?? null) ? $json['token_uri'] : 'https://oauth2.googleapis.com/token',
                ]
                : false;
        }

        return $this->account === false ? null : $this->account;
    }
}
