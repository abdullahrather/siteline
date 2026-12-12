<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\WorkOrder;

$address = ['name' => 'Main shop', 'street' => 'Lindenstraße 12', 'postal_code' => '10969', 'city' => 'Berlin', 'country' => 'DE'];

it('adds a site to a customer', function () use ($address) {
    $office = member(Role::Office);
    $customer = Customer::factory()->for($office->company)->create();

    $this->postJson("/api/customers/{$customer->id}/sites", $address)
        ->assertCreated()
        ->assertJsonPath('data.city', 'Berlin')
        ->assertJsonPath('data.customer_id', $customer->id);

    expect(Site::sole()->company_id)->toBe($office->company_id);
});

it('needs an address with a two-letter country code', function () use ($address) {
    $office = member(Role::Office);
    $customer = Customer::factory()->for($office->company)->create();

    $this->postJson("/api/customers/{$customer->id}/sites", [...$address, 'street' => '', 'country' => 'Germany'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['street', 'country']);
});

it('updates a site', function () use ($address) {
    $office = member(Role::Office);
    $site = Site::factory()->for(Customer::factory()->for($office->company))->create();

    $this->putJson("/api/sites/{$site->id}", [...$address, 'city' => 'Potsdam'])->assertJsonPath('data.city', 'Potsdam');
});

it('keeps sites with jobs', function () {
    $office = member(Role::Office);
    $busy = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($office->company)))->create()->site;
    $idle = Site::factory()->for(Customer::factory()->for($office->company))->create();

    $this->deleteJson("/api/sites/{$busy->id}")->assertConflict();
    $this->deleteJson("/api/sites/{$idle->id}")->assertNoContent();
});

it('answers not found for another company\'s sites and customers', function () use ($address) {
    member(Role::Office);
    $theirs = Site::factory()->create();

    $this->putJson("/api/sites/{$theirs->id}", $address)->assertNotFound();
    $this->postJson("/api/customers/{$theirs->customer_id}/sites", $address)->assertNotFound();
});

it('keeps site changes away from workers', function () use ($address) {
    $worker = member(Role::Worker);
    $site = Site::factory()->for(Customer::factory()->for($worker->company))->create();

    $this->putJson("/api/sites/{$site->id}", $address)->assertForbidden();
    $this->postJson("/api/customers/{$site->customer_id}/sites", $address)->assertForbidden();
});
