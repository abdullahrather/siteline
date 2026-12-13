<?php

use App\Enums\Role;
use App\Models\Company;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

/*
|--------------------------------------------------------------------------
| Test Case
|--------------------------------------------------------------------------
|
| The closure you provide to your test functions is always bound to a specific PHPUnit test
| case class. By default, that class is "PHPUnit\Framework\TestCase". Of course, you may
| need to change it using the "pest()" function to bind different classes or traits.
|
*/

pest()->extend(TestCase::class)
    ->use(RefreshDatabase::class)
    ->in('Feature');

/*
|--------------------------------------------------------------------------
| Expectations
|--------------------------------------------------------------------------
|
| When you're writing tests, you often need to check that values meet certain conditions. The
| "expect()" function gives you access to a set of "expectations" methods that you can use
| to assert different things. Of course, you may extend the Expectation API at any time.
|
*/

expect()->extend('toBeOne', function () {
    return $this->toBe(1);
});

/*
|--------------------------------------------------------------------------
| Functions
|--------------------------------------------------------------------------
|
| While Pest is very powerful out-of-the-box, you may have some testing code specific to your
| project that you don't want to repeat in every file. Here you can also expose helpers as
| global functions to help you to reduce the number of lines of code in your test files.
|
*/

function something()
{
    // ..
}

/** A signed-in team member with the given role, in their own company unless one is given. */
function member(Role $role, ?Company $company = null): User
{
    $user = User::factory()->role($role)->create($company ? ['company_id' => $company->id] : []);
    test()->actingAs($user);

    return $user;
}

/** A real 1×1 image, as the server image has no GD to draw fake ones. */
function fakeImage(string $name): UploadedFile
{
    $bytes = str_ends_with($name, '.png')
        ? 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=='
        : '/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA=';

    return UploadedFile::fake()->createWithContent($name, base64_decode($bytes));
}

/** A finished job: 1 h 50 min of work, 4 sockets and 6 m of cable. */
function invoiceJob(User $user): WorkOrder
{
    $user->company->update([
        'street' => 'Gneisenaustraße 44', 'postal_code' => '10961', 'city' => 'Berlin', 'vat_id' => 'DE999999999',
        'email' => 'office@lindqvist.example', 'phone' => '+49 30 5550 1234', 'iban' => 'DE89370400440532013000', 'hourly_rate' => '68.00', 'vat_rate' => '19.00', 'payment_days' => 14,
    ]);
    $customer = Customer::factory()->for($user->company)->create([
        'name' => 'Hoffmann Bakery', 'email' => 'orders@hoffmann.example', 'street' => 'Lindenstraße 12', 'postal_code' => '10969', 'city' => 'Berlin', 'country' => 'DE',
    ]);
    $job = WorkOrder::factory()->for(Site::factory()->for($customer))->create(['title' => 'Replace kitchen sockets']);
    $job->timeEntries()->forceCreate(['user_id' => $user->id, 'started_at' => '2026-12-14 07:00:00', 'ended_at' => '2026-12-14 08:50:00']);
    $job->timeEntries()->forceCreate(['user_id' => $user->id, 'started_at' => '2026-12-14 09:00:00', 'ended_at' => null]);
    $job->materials()->forceCreate(['user_id' => $user->id, 'description' => 'Socket outlet', 'quantity' => 4, 'unit' => 'piece']);
    $job->materials()->forceCreate(['user_id' => $user->id, 'description' => 'Cable', 'quantity' => 6, 'unit' => 'metre']);

    return $job;
}

/** Lines for PUT /api/invoices/{id}. */
function invoiceLines(): array
{
    return [
        ['description' => 'Labour', 'quantity' => 1.83, 'unit' => 'hour', 'unit_price' => 68, 'vat_rate' => 19],
        ['description' => 'Socket outlet', 'quantity' => 4, 'unit' => 'piece', 'unit_price' => 8.9, 'vat_rate' => 19],
        ['description' => 'Cable', 'quantity' => 6, 'unit' => 'metre', 'unit_price' => '1.20', 'vat_rate' => 19],
    ];
}
