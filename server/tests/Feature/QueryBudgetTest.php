<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Quote;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

// Lists answer in as many database queries for 10 rows as for 2: each relation is loaded once for
// the page, never once per row. Lazy loading is also an error outside production
// (AppServiceProvider), so a missed eager load fails the tests that reach it.

/** How many database queries GET [uri] runs for [user]. */
function queryCount(User $user, string $uri): int
{
    // A fresh copy, as a real request starts with nothing loaded.
    test()->actingAs($user->fresh());
    DB::flushQueryLog();
    DB::enableQueryLog();
    test()->getJson($uri)->assertOk();
    DB::disableQueryLog();

    return count(DB::getQueryLog());
}

/**
 * A customer with an accepted quote whose job is scheduled for tomorrow and assigned to
 * [worker], with a checklist item, time, material and a draft invoice.
 */
function busyCustomer(User $owner, User $worker): void
{
    test()->actingAs($owner);
    $customer = Customer::factory()->for($owner->company)->create();
    $site = Site::factory()->for($customer)->create();
    $quoteId = test()->postJson('/api/quotes', [
        'customer_id' => $customer->id,
        'site_id' => $site->id,
        'title' => 'Garden lighting',
        'currency' => 'EUR',
        'valid_until' => '2027-01-13',
        'lines' => [['description' => 'Garden spotlight', 'quantity' => 6, 'unit' => 'piece', 'unit_price' => 39.9, 'vat_rate' => 19]],
    ])->assertCreated()->json('data.id');
    test()->postJson("/api/quotes/{$quoteId}/send")->assertOk();
    test()->postJson("/api/quotes/{$quoteId}/accept")->assertOk();

    $job = WorkOrder::query()->findOrFail(Quote::query()->findOrFail($quoteId)->work_order_id);
    $job->forceFill(['starts_at' => '2026-12-15 08:00:00', 'ends_at' => '2026-12-15 10:00:00'])->save();
    $job->assignees()->attach($worker);
    $job->checklistItems()->create(['position' => 0, 'label' => 'Test the lights']);
    $job->timeEntries()->forceCreate(['user_id' => $worker->id, 'started_at' => '2026-12-14 07:00:00', 'ended_at' => '2026-12-14 08:00:00']);
    $job->materials()->forceCreate(['user_id' => $worker->id, 'description' => 'Cable', 'quantity' => 6, 'unit' => 'metre']);
    test()->postJson("/api/jobs/{$job->id}/invoice")->assertSuccessful();
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 09:00:00'));

it('runs as many queries for a long list as for a short one', function () {
    $owner = member(Role::Owner);
    $owner->company->update(['hourly_rate' => '68.00', 'vat_rate' => '19.00']);
    $worker = member(Role::Worker, $owner->company);
    $lists = [
        [$owner, '/api/jobs'],
        [$owner, '/api/customers'],
        [$owner, '/api/quotes'],
        [$owner, '/api/invoices'],
        [$owner, '/api/team'],
        [$worker, '/api/sync'],
        [$worker, '/api/notifications'],
    ];

    foreach (range(1, 2) as $_) {
        busyCustomer($owner, $worker);
    }
    $few = array_map(fn (array $list) => queryCount(...$list), $lists);

    foreach (range(1, 8) as $_) {
        busyCustomer($owner, $worker);
    }
    $many = array_map(fn (array $list) => queryCount(...$list), $lists);

    expect(array_combine(array_column($lists, 1), $many))
        ->toBe(array_combine(array_column($lists, 1), $few));
});
