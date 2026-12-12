<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;

$address = ['name' => null, 'street' => 'Lindenstraße 12', 'postal_code' => '10969', 'city' => 'Berlin', 'country' => 'DE'];

it('finds a new site on the map', function () use ($address) {
    $this->geocoderAnswer = Http::response([['lat' => '52.5045123', 'lon' => '13.3980456']]);
    $office = member(Role::Office);
    $customer = Customer::factory()->for($office->company)->create();

    $this->postJson("/api/customers/{$customer->id}/sites", $address)
        ->assertCreated()
        ->assertJsonPath('data.latitude', 52.504512)
        ->assertJsonPath('data.longitude', 13.398046);

    Http::assertSent(fn (Request $request) => $request['street'] === 'Lindenstraße 12'
        && $request['postalcode'] === '10969'
        && $request['countrycodes'] === 'de'
        && str_starts_with($request->header('User-Agent')[0], 'Siteline'));
});

it('saves a site the geocoder doesn\'t know, without a location', function () use ($address) {
    $office = member(Role::Office);
    $customer = Customer::factory()->for($office->company)->create();

    $this->postJson("/api/customers/{$customer->id}/sites", $address)
        ->assertCreated()
        ->assertJsonPath('data.latitude', null);
});

it('saves a site when the geocoder can\'t be reached', function () use ($address) {
    $this->geocoderAnswer = fn () => throw new ConnectionException('Timed out');
    $office = member(Role::Office);
    $customer = Customer::factory()->for($office->company)->create();

    $this->postJson("/api/customers/{$customer->id}/sites", $address)
        ->assertCreated()
        ->assertJsonPath('data.longitude', null);
});

it('looks the site up again only when the address changes', function () {
    $office = member(Role::Office);
    $site = Site::factory()->for(Customer::factory()->for($office->company))->create(['latitude' => 52.5, 'longitude' => 13.4]);
    $this->geocoderAnswer = Http::response([['lat' => '52.4', 'lon' => '13.06']]);

    $this->putJson("/api/sites/{$site->id}", [...$site->only(['street', 'postal_code', 'city', 'country']), 'name' => 'Renamed'])
        ->assertJsonPath('data.latitude', 52.5);
    Http::assertNothingSent();

    $this->putJson("/api/sites/{$site->id}", [...$site->only(['street', 'postal_code', 'country']), 'city' => 'Potsdam'])
        ->assertJsonPath('data.latitude', 52.4)
        ->assertJsonPath('data.longitude', 13.06);
});
