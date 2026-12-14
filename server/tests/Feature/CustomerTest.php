<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\WorkOrder;

it('lists the company\'s customers by name, with their site count', function () {
    $office = member(Role::Office);
    $zeta = Customer::factory()->for($office->company)->create(['name' => 'Zeta Shop']);
    Site::factory()->count(2)->for($zeta)->create();
    Customer::factory()->for($office->company)->create(['name' => 'Alpha Bakery']);
    Customer::factory()->create(['name' => 'Another company\'s customer']);

    $this->getJson('/api/customers')
        ->assertOk()
        ->assertJsonPath('data.*.name', ['Alpha Bakery', 'Zeta Shop'])
        ->assertJsonPath('data.1.sites_count', 2);
});

it('searches customers by name, email or phone', function () {
    $office = member(Role::Office);
    // Fixed phone numbers: a random one can contain the 555 searched for below.
    Customer::factory()->for($office->company)->create(['name' => 'Hoffmann Bakery', 'email' => 'a@example.com', 'phone' => '+49 30 1234']);
    Customer::factory()->for($office->company)->create(['name' => 'Greta', 'email' => 'greta@hoffmann.example', 'phone' => '+49 30 6789']);
    Customer::factory()->for($office->company)->create(['name' => 'Wolf', 'phone' => '+49 30 555']);

    $this->getJson('/api/customers?q=hoffmann')->assertJsonCount(2, 'data');
    $this->getJson('/api/customers?q=555')->assertJsonPath('data.*.name', ['Wolf']);
});

it('keeps customers away from workers', function () {
    $worker = member(Role::Worker);
    $customer = Customer::factory()->for($worker->company)->create();

    $this->getJson('/api/customers')->assertForbidden();
    $this->getJson("/api/customers/{$customer->id}")->assertForbidden();
    $this->postJson('/api/customers', ['name' => 'New'])->assertForbidden();
});

it('creates a customer in the member\'s own company', function () {
    $office = member(Role::Office);

    $this->postJson('/api/customers', ['name' => 'Café Nordlicht', 'email' => 'hallo@example.com'])
        ->assertCreated()
        ->assertJsonPath('data.name', 'Café Nordlicht')
        ->assertJsonPath('data.sites', []);

    expect(Customer::sole()->company_id)->toBe($office->company_id);
});

it('checks customer details', function () {
    member(Role::Office);

    $this->postJson('/api/customers', ['email' => 'not-an-email'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['name', 'email']);
});

it('keeps a billing address, whole or not at all', function () {
    member(Role::Office);

    $this->postJson('/api/customers', ['name' => 'Café Nordlicht', 'street' => 'Oranienstraße 88', 'postal_code' => '10999', 'city' => 'Berlin', 'country' => 'DE'])
        ->assertCreated()
        ->assertJsonPath('data.street', 'Oranienstraße 88')
        ->assertJsonPath('data.country', 'DE');
    $this->postJson('/api/customers', ['name' => 'Half an address', 'street' => 'Oranienstraße 88', 'country' => 'de'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['postal_code', 'city', 'country']);
});

it('keeps the VAT ID and buyer reference e-invoices carry', function () {
    member(Role::Office);

    $this->postJson('/api/customers', ['name' => 'Kaya Property Management', 'vat_id' => 'de 123 456 789', 'buyer_reference' => '991-12345-67', 'peppol_id' => '0204:991-12345-67'])
        ->assertCreated()
        ->assertJsonPath('data.vat_id', 'DE123456789')
        ->assertJsonPath('data.buyer_reference', '991-12345-67')
        ->assertJsonPath('data.peppol_id', '0204:991-12345-67');
    $this->postJson('/api/customers', ['name' => 'Wrong', 'vat_id' => '123456789', 'buyer_reference' => str_repeat('1', 101), 'peppol_id' => 'DE123456789'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['vat_id', 'buyer_reference', 'peppol_id']);
});

it('shows and updates a customer with its sites', function () {
    $office = member(Role::Office);
    $customer = Customer::factory()->for($office->company)->create();
    Site::factory()->for($customer)->create(['city' => 'Berlin']);

    $this->getJson("/api/customers/{$customer->id}")->assertJsonPath('data.sites.0.city', 'Berlin');
    $this->putJson("/api/customers/{$customer->id}", ['name' => 'Renamed'])->assertJsonPath('data.name', 'Renamed');
});

it('answers not found for another company\'s customer', function () {
    member(Role::Owner);
    $theirs = Customer::factory()->create();

    $this->getJson("/api/customers/{$theirs->id}")->assertNotFound();
    $this->putJson("/api/customers/{$theirs->id}", ['name' => 'Taken'])->assertNotFound();
    $this->deleteJson("/api/customers/{$theirs->id}")->assertNotFound();
    expect($theirs->fresh()->name)->not->toBe('Taken');
});

it('answers not found for an ID that is not a UUID', function () {
    member(Role::Owner);

    $this->getJson('/api/customers/123')->assertNotFound();
});

it('deletes a customer only while it has no jobs', function () {
    $office = member(Role::Office);
    $busy = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($office->company)))->create()->customer;
    $idle = Customer::factory()->for($office->company)->create();

    $this->deleteJson("/api/customers/{$busy->id}")->assertConflict()->assertJsonPath('message', 'This customer has jobs, so it can\'t be deleted.');
    $this->deleteJson("/api/customers/{$idle->id}")->assertNoContent();
    expect(Customer::pluck('id')->all())->toBe([$busy->id]);
});

it('pages through customers, 50 at a time', function () {
    $office = member(Role::Office);
    Customer::factory()->count(51)->for($office->company)->create();

    $this->getJson('/api/customers')->assertJsonCount(50, 'data')->assertJsonPath('meta.last_page', 2);
    $this->getJson('/api/customers?page=2')->assertJsonCount(1, 'data');
    $this->getJson('/api/customers?page=0')->assertJsonValidationErrors('page');
});
