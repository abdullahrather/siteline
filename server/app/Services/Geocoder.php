<?php

namespace App\Services;

use App\Models\Site;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Finds where a site's address is, with a Nominatim server (OpenStreetMap's geocoder).
 * The public one is free for light use; a busy installation should run its own.
 */
class Geocoder
{
    /** Sets the site's coordinates from its address, or clears them when it isn't found. */
    public function locate(Site $site): void
    {
        [$site->latitude, $site->longitude] = $this->find($site) ?? [null, null];
    }

    /** @return array{0: float, 1: float}|null */
    private function find(Site $site): ?array
    {
        try {
            $response = Http::baseUrl(config()->string('services.geocoder.url'))
                ->withUserAgent('Siteline (https://github.com/abdullahrather/siteline)')
                ->timeout(5)
                ->get('/search', [
                    'street' => $site->street,
                    'postalcode' => $site->postal_code,
                    'city' => $site->city,
                    'countrycodes' => strtolower($site->country),
                    'format' => 'jsonv2',
                    'limit' => 1,
                ]);
        } catch (ConnectionException $exception) {
            Log::warning('Geocoder not reachable', ['message' => $exception->getMessage()]);

            return null;
        }
        $place = $response->successful() ? $response->json('0') : null;
        if (! is_array($place) || ! is_numeric($place['lat'] ?? null) || ! is_numeric($place['lon'] ?? null)) {
            return null;
        }

        // Six decimals, as stored: about 10 cm.
        return [round((float) $place['lat'], 6), round((float) $place['lon'], 6)];
    }
}
