<?php

use App\Enums\Role;

$details = [
    'name' => 'Lindqvist Electrical',
    'street' => 'Gneisenaustraße 44',
    'postal_code' => '10961',
    'city' => 'Berlin',
    'country' => 'DE',
    'currency' => 'EUR',
    'email' => 'office@example.com',
    'phone' => '+49 30 5550 1234',
    'vat_id' => 'de 999 999 999',
    'tax_number' => '11/222/33333',
    'iban' => 'de89 3704 0044 0532 0130 00',
    'bic' => 'lindDEB1xxx',
    'hourly_rate' => 68.5,
    'vat_rate' => 19,
    'payment_days' => 14,
    'peppol_id' => '9930:DE999999999',
];

it('lets the owner fill in the billing details, tidying IBAN and VAT ID', function () use ($details) {
    member(Role::Owner);

    $this->putJson('/api/company', $details)
        ->assertOk()
        ->assertJsonPath('data.name', 'Lindqvist Electrical')
        ->assertJsonPath('data.vat_id', 'DE999999999')
        ->assertJsonPath('data.iban', 'DE89370400440532013000')
        ->assertJsonPath('data.bic', 'LINDDEB1XXX')
        ->assertJsonPath('data.hourly_rate', 68.5)
        ->assertJsonPath('data.vat_rate', 19)
        ->assertJsonPath('data.payment_days', 14)
        ->assertJsonPath('data.peppol_id', '9930:DE999999999');

    $this->getJson('/api/company')->assertOk()->assertJsonPath('data.city', 'Berlin');
});

it('shows the billing details to the office, but only owners change them', function () use ($details) {
    $office = member(Role::Office);
    $office->company->update(['iban' => 'DE89370400440532013000']);

    $this->getJson('/api/company')->assertOk()->assertJsonPath('data.iban', 'DE89370400440532013000');
    $this->putJson('/api/company', $details)->assertForbidden();
});

it('keeps the billing details from workers', function () {
    member(Role::Worker);

    $this->getJson('/api/company')->assertForbidden();
    $this->getJson('/api/me')->assertOk()->assertJsonMissingPath('user.company.iban');
});

it('checks the billing details', function () use ($details) {
    member(Role::Owner);

    $this->putJson('/api/company', [...$details, 'country' => 'Germany', 'currency' => 'euro', 'iban' => '1234', 'vat_id' => '999999999', 'vat_rate' => 120, 'hourly_rate' => -1, 'payment_days' => 1000, 'peppol_id' => 'DE999999999'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['country', 'currency', 'iban', 'vat_id', 'vat_rate', 'hourly_rate', 'payment_days', 'peppol_id']);
});

it('leaves the billing details empty until they are known', function () {
    member(Role::Owner);

    $this->putJson('/api/company', ['name' => 'Just started', 'country' => 'GB', 'currency' => 'GBP'])
        ->assertOk()
        ->assertJsonPath('data.currency', 'GBP')
        ->assertJsonPath('data.iban', null)
        ->assertJsonPath('data.hourly_rate', null);
});
