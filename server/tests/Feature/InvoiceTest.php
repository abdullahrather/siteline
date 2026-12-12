<?php

use App\Enums\InvoiceStatus;
use App\Enums\Role;
use App\Models\Customer;
use App\Models\Invoice;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Carbon\CarbonImmutable;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use Smalot\PdfParser\Parser;

/** A finished job: 1 h 50 min of work, 4 sockets and 6 m of cable. */
function invoiceJob(User $user): WorkOrder
{
    $user->company->update([
        'street' => 'Gneisenaustraße 44', 'postal_code' => '10961', 'city' => 'Berlin', 'vat_id' => 'DE999999999',
        'iban' => 'DE89370400440532013000', 'hourly_rate' => '68.00', 'vat_rate' => '19.00', 'payment_days' => 14,
    ]);
    $customer = Customer::factory()->for($user->company)->create([
        'name' => 'Hoffmann Bakery', 'street' => 'Lindenstraße 12', 'postal_code' => '10969', 'city' => 'Berlin', 'country' => 'DE',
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

function issuedInvoice(User $office): Invoice
{
    $job = invoiceJob($office);
    $id = test()->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    test()->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'lines' => invoiceLines()])->assertOk();
    test()->postJson("/api/invoices/{$id}/issue")->assertOk();

    return Invoice::findOrFail($id);
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 10:00:00'));

it('starts a draft from the job\'s time and materials, once', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);

    $response = $this->postJson("/api/jobs/{$job->id}/invoice")
        ->assertCreated()
        ->assertJsonPath('data.status', 'draft')
        ->assertJsonPath('data.number', null)
        ->assertJsonPath('data.title', 'Replace kitchen sockets')
        ->assertJsonPath('data.currency', 'EUR')
        ->assertJsonPath('data.customer.name', 'Hoffmann Bakery')
        ->assertJsonPath('data.job.id', $job->id)
        ->assertJsonPath('data.buyer.street', 'Lindenstraße 12')
        ->assertJsonCount(3, 'data.lines')
        // The running timer doesn't count: 1 h 50 min is 1.83 hours.
        ->assertJsonPath('data.lines.0.description', 'Labour: Replace kitchen sockets')
        ->assertJsonPath('data.lines.0.quantity', 1.83)
        ->assertJsonPath('data.lines.0.unit', 'hour')
        ->assertJsonPath('data.lines.0.unit_price', 68)
        ->assertJsonPath('data.lines.0.vat_rate', 19)
        ->assertJsonPath('data.lines.0.net', 124.44)
        ->assertJsonPath('data.lines.1.description', 'Socket outlet')
        ->assertJsonPath('data.lines.1.unit_price', 0)
        ->assertJsonPath('data.gross', 148.08);

    $this->postJson("/api/jobs/{$job->id}/invoice")->assertOk()->assertJsonPath('data.id', $response->json('data.id'));
    expect(Invoice::count())->toBe(1);
});

it('writes the line texts in the app\'s language', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);

    $this->postJson("/api/jobs/{$job->id}/invoice?locale=de")->assertJsonPath('data.lines.0.description', 'Arbeitszeit: Replace kitchen sockets');
});

it('keeps invoices from workers', function () {
    $worker = member(Role::Worker);
    $job = invoiceJob($worker);
    $job->assignees()->attach($worker);
    $invoice = Invoice::startFor($job);

    $this->postJson("/api/jobs/{$job->id}/invoice")->assertForbidden();
    $this->getJson('/api/invoices')->assertForbidden();
    $this->getJson("/api/invoices/{$invoice->id}")->assertForbidden();
    $this->getJson("/api/invoices/{$invoice->id}/pdf")->assertForbidden();
});

it('answers not found for another company\'s invoice', function () {
    $theirs = Invoice::startFor(invoiceJob(User::factory()->role(Role::Owner)->create()));
    member(Role::Owner);

    $this->getJson("/api/invoices/{$theirs->id}")->assertNotFound();
    $this->putJson("/api/invoices/{$theirs->id}", ['title' => 'Mine', 'currency' => 'EUR', 'lines' => invoiceLines()])->assertNotFound();
});

it('changes a draft and adds up per VAT rate, to the cent', function () {
    $office = member(Role::Office);
    $invoice = Invoice::startFor(invoiceJob($office));

    $this->putJson("/api/invoices/{$invoice->id}", ['title' => 'Kitchen sockets', 'currency' => 'GBP', 'lines' => [
        ['description' => 'Labour', 'quantity' => 1.83, 'unit' => 'hour', 'unit_price' => 68, 'vat_rate' => 19],
        ['description' => 'Book', 'quantity' => 3, 'unit' => 'piece', 'unit_price' => 0.33, 'vat_rate' => 7],
        ['description' => 'Discount', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => -4.44, 'vat_rate' => 19],
    ]])
        ->assertOk()
        ->assertJsonPath('data.title', 'Kitchen sockets')
        ->assertJsonPath('data.currency', 'GBP')
        ->assertJsonCount(3, 'data.lines')
        ->assertJsonPath('data.net', 120.99)
        ->assertJsonPath('data.vat_rates', [
            ['rate' => 19, 'net' => 120, 'vat' => 22.8],
            ['rate' => 7, 'net' => 0.99, 'vat' => 0.07],
        ])
        ->assertJsonPath('data.vat', 22.87)
        ->assertJsonPath('data.gross', 143.86);
});

it('checks the draft', function () {
    $office = member(Role::Office);
    $invoice = Invoice::startFor(invoiceJob($office));

    $this->putJson("/api/invoices/{$invoice->id}", ['title' => '', 'currency' => 'euro', 'lines' => []])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['title', 'currency', 'lines']);
    $this->putJson("/api/invoices/{$invoice->id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'lines' => [
        ['description' => '', 'quantity' => 0, 'unit' => 'bucket', 'unit_price' => 1.234, 'vat_rate' => 101],
    ]])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['lines.0.description', 'lines.0.quantity', 'lines.0.unit', 'lines.0.unit_price', 'lines.0.vat_rate']);
});

it('says what is missing before an invoice can be issued', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $office->company->update(['street' => null, 'vat_id' => null]);
    $job->customer->update(['street' => null, 'postal_code' => null, 'city' => null, 'country' => null]);
    $invoice = Invoice::startFor($job);
    $invoice->lines()->delete();

    $this->postJson("/api/invoices/{$invoice->id}/issue")
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['company', 'customer', 'lines']);
    expect($invoice->fresh()->status)->toBe(InvoiceStatus::Draft);
});

it('issues with the next number, dated in the company\'s time zone, and fixes it', function () {
    $office = member(Role::Office);
    $first = issuedInvoice($office);
    // 23:30 in Berlin is the next day already.
    Carbon::setTestNow('2026-12-14 23:30:00');
    $second = issuedInvoice($office);

    expect($first->number)->toBe('2026-0001')
        ->and($first->issued_on->toDateString())->toBe('2026-12-14')
        ->and($first->due_on->toDateString())->toBe('2026-12-28')
        ->and($second->number)->toBe('2026-0002')
        ->and($second->issued_on->toDateString())->toBe('2026-12-15');

    $this->putJson("/api/invoices/{$first->id}", ['title' => 'Changed', 'currency' => 'EUR', 'lines' => invoiceLines()])->assertConflict();
    $this->postJson("/api/invoices/{$first->id}/issue")->assertConflict();
    $this->deleteJson("/api/invoices/{$first->id}")->assertConflict();
    $this->deleteJson("/api/jobs/{$first->work_order_id}")->assertConflict();
});

it('issues an invoice once, even when two requests issue it at the same moment', function () {
    $office = member(Role::Office);
    $invoice = Invoice::startFor(invoiceJob($office));
    // Both requests loaded the draft before either issued it.
    $first = Invoice::with('lines', 'company', 'customer')->findOrFail($invoice->id);
    $second = Invoice::with('lines', 'company', 'customer')->findOrFail($invoice->id);
    $today = CarbonImmutable::parse('2026-12-14');

    expect($first->issue($today))->toBeTrue()
        ->and($second->issue($today))->toBeFalse()
        ->and($invoice->fresh()->number)->toBe('2026-0001')
        ->and($second->lockDraft())->toBeFalse();
});

it('starts numbering again each year, and per company', function () {
    $office = member(Role::Office);
    issuedInvoice($office);
    Carbon::setTestNow('2027-01-04 10:00:00');
    expect(issuedInvoice($office)->number)->toBe('2027-0001');

    member(Role::Office);
    expect(issuedInvoice(auth()->user())->number)->toBe('2027-0001');
});

it('keeps who it\'s from and to as they were when it was issued', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);
    $invoice->customer->update(['street' => 'Am Speicher 3']);
    $office->company->update(['name' => 'Renamed']);

    $this->getJson("/api/invoices/{$invoice->id}")
        ->assertJsonPath('data.buyer.street', 'Lindenstraße 12')
        ->assertJsonPath('data.seller.name', $invoice->seller['name'])
        ->assertJsonPath('data.seller.iban', 'DE89370400440532013000');
    expect($invoice->seller['name'])->not->toBe('Renamed');
});

it('records the payment, and takes it back', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);

    $this->putJson("/api/invoices/{$invoice->id}/payment", ['paid_on' => '2026-12-13'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('paid_on');
    $this->putJson("/api/invoices/{$invoice->id}/payment", ['paid_on' => '2026-12-20'])
        ->assertOk()
        ->assertJsonPath('data.status', 'paid')
        ->assertJsonPath('data.paid_on', '2026-12-20');
    $this->putJson("/api/invoices/{$invoice->id}/payment", ['paid_on' => null])
        ->assertOk()
        ->assertJsonPath('data.status', 'issued')
        ->assertJsonPath('data.paid_on', null);

    $draft = Invoice::startFor(invoiceJob($office));
    $this->putJson("/api/invoices/{$draft->id}/payment", ['paid_on' => '2026-12-20'])->assertConflict();
});

it('marks unpaid invoices overdue after the due date', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);

    Carbon::setTestNow('2026-12-28 10:00:00');
    $this->getJson("/api/invoices/{$invoice->id}")->assertJsonPath('data.overdue', false);
    Carbon::setTestNow('2026-12-29 10:00:00');
    $this->getJson("/api/invoices/{$invoice->id}")->assertJsonPath('data.overdue', true);
    $this->putJson("/api/invoices/{$invoice->id}/payment", ['paid_on' => '2026-12-29'])->assertJsonPath('data.overdue', false);
});

it('lists the company\'s invoices, newest first, by status', function () {
    $office = member(Role::Office);
    $issued = issuedInvoice($office);
    Carbon::setTestNow('2026-12-14 11:00:00');
    $draft = Invoice::startFor(invoiceJob($office));
    Invoice::startFor(invoiceJob(User::factory()->role(Role::Owner)->create())); // Another company's.

    $this->getJson('/api/invoices')->assertOk()->assertJsonCount(2, 'data')
        ->assertJsonPath('data.0.id', $draft->id)
        ->assertJsonPath('data.1.id', $issued->id);
    $this->getJson('/api/invoices?status=issued')->assertJsonCount(1, 'data')->assertJsonPath('data.0.number', '2026-0001');
});

it('keeps the job\'s customer while it has an invoice', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    Invoice::startFor($job);
    $other = Site::factory()->for(Customer::factory()->for($office->company))->create();
    $fields = ['title' => $job->title, 'status' => 'done', 'assignee_ids' => []];

    $this->putJson("/api/jobs/{$job->id}", [...$fields, 'customer_id' => $other->customer_id, 'site_id' => $other->id])
        ->assertConflict();
    expect($job->fresh()->customer_id)->toBe($job->customer_id);

    // Other changes go through.
    $this->putJson("/api/jobs/{$job->id}", [...$fields, 'title' => 'Renamed', 'customer_id' => $job->customer_id, 'site_id' => $job->site_id])
        ->assertOk()
        ->assertJsonPath('data.title', 'Renamed');
});

it('deletes a draft, after which the job can start a new one or go', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $first = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');

    $this->deleteJson("/api/jobs/{$job->id}")->assertConflict();
    $this->deleteJson("/api/invoices/{$first}")->assertNoContent();
    $this->postJson("/api/jobs/{$job->id}/invoice")->assertCreated();
    Invoice::query()->delete();
    $this->deleteJson("/api/jobs/{$job->id}")->assertNoContent();
});

it('makes the PDF, marking drafts as such', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);
    $parse = fn (string $pdf) => (new Parser)->parseContent($pdf)->getText();

    $text = $parse($this->get("/api/invoices/{$invoice->id}/pdf?locale=de")
        ->assertOk()
        ->assertDownload('rechnung-2026-0001.pdf')
        ->getContent());
    expect($text)->toContain('Rechnung 2026-0001', 'Hoffmann Bakery', 'Lindenstraße 12', '14.12.2026', '28.12.2026')
        ->toContain('1,83 Std.', '124,44', '167,24', 'USt. 19 %', '31,78', '199,02', 'DE89370400440532013000')
        ->not->toContain('Entwurf');

    $draft = Invoice::startFor(invoiceJob($office));
    expect($parse($this->get("/api/invoices/{$draft->id}/pdf?locale=en")->assertOk()->getContent()))
        ->toContain('Draft – not a valid invoice yet', 'Total due');
});

it('records materials in pieces, metres and so on, not hours', function () {
    $worker = member(Role::Worker);
    $job = invoiceJob($worker);
    $job->assignees()->attach($worker);

    $this->putJson('/api/materials/'.Str::uuid(), ['job_id' => $job->id, 'description' => 'Work', 'quantity' => 1, 'unit' => 'hour'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('unit');
});
