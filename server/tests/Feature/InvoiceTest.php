<?php

use App\Enums\InvoiceStatus;
use App\Enums\Role;
use App\Models\Customer;
use App\Models\Invoice;
use App\Models\Site;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use Smalot\PdfParser\Parser;

function issuedInvoice(User $office): Invoice
{
    $job = invoiceJob($office);
    $id = test()->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    test()->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14', 'lines' => invoiceLines()])->assertOk();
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
        // The day of the finished time entry, in Berlin.
        ->assertJsonPath('data.service_from', '2026-12-14')
        ->assertJsonPath('data.service_until', null)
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

it('dates the work from its time entries in the company\'s time zone, or else from the plan', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    // Ends after midnight in Berlin, so the work ran into the 16th.
    $job->timeEntries()->forceCreate(['user_id' => $office->id, 'started_at' => '2026-12-15 21:00:00', 'ended_at' => '2026-12-15 23:30:00']);
    expect(Invoice::startFor($job->fresh()))
        ->service_from->toDateString()->toBe('2026-12-14')
        ->service_until->toDateString()->toBe('2026-12-16');

    $planned = invoiceJob($office);
    $planned->timeEntries()->delete();
    $planned->update(['starts_at' => '2026-12-17 07:00:00', 'ends_at' => '2026-12-17 09:00:00']);
    expect(Invoice::startFor($planned->fresh()))
        ->service_from->toDateString()->toBe('2026-12-17')
        ->service_until->toBeNull();

    $unplanned = invoiceJob($office);
    $unplanned->timeEntries()->delete();
    $unplanned->update(['starts_at' => null, 'ends_at' => null]);
    expect(Invoice::startFor($unplanned->fresh())->service_from)->toBeNull();
});

it('changes a draft and adds up per VAT rate, to the cent', function () {
    $office = member(Role::Office);
    $invoice = Invoice::startFor(invoiceJob($office));

    $this->putJson("/api/invoices/{$invoice->id}", ['title' => 'Kitchen sockets', 'currency' => 'GBP', 'service_from' => '2026-12-10', 'service_until' => '2026-12-12', 'lines' => [
        ['description' => 'Labour', 'quantity' => 1.83, 'unit' => 'hour', 'unit_price' => 68, 'vat_rate' => 19],
        ['description' => 'Book', 'quantity' => 3, 'unit' => 'piece', 'unit_price' => 0.33, 'vat_rate' => 7],
        ['description' => 'Discount', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => -4.44, 'vat_rate' => 19],
    ]])
        ->assertOk()
        ->assertJsonPath('data.title', 'Kitchen sockets')
        ->assertJsonPath('data.currency', 'GBP')
        ->assertJsonPath('data.service_from', '2026-12-10')
        ->assertJsonPath('data.service_until', '2026-12-12')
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
    // A period ends after it starts, and has a start.
    $this->putJson("/api/invoices/{$invoice->id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'lines' => invoiceLines(), 'service_from' => '2026-12-14', 'service_until' => '2026-12-14'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['service_until']);
    $this->putJson("/api/invoices/{$invoice->id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'lines' => invoiceLines(), 'service_until' => '2026-12-14'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['service_from']);
});

it('says what is missing before an invoice can be issued', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $office->company->update(['street' => null, 'vat_id' => null]);
    $job->customer->update(['street' => null, 'postal_code' => null, 'city' => null, 'country' => null]);
    $invoice = Invoice::startFor($job);
    $invoice->lines()->delete();
    $invoice->update(['service_from' => null]);

    $this->postJson("/api/invoices/{$invoice->id}/issue")
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['company', 'customer', 'lines', 'service_from']);
    expect($invoice->fresh()->status)->toBe(InvoiceStatus::Draft);
});

it('issues only once the company has what e-invoices need: email, phone and IBAN', function () {
    $office = member(Role::Office);
    $invoice = Invoice::startFor(invoiceJob($office));
    $office->company->update(['email' => null, 'phone' => null, 'iban' => null]);

    $this->postJson("/api/invoices/{$invoice->id}/issue")
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['company'])
        ->assertJsonMissingValidationErrors(['customer', 'lines']);

    $office->company->update(['email' => 'office@lindqvist.example', 'phone' => '+49 30 5550 1234', 'iban' => 'DE89370400440532013000']);
    $this->postJson("/api/invoices/{$invoice->id}/issue")->assertOk();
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

it('cancels an issued invoice with a credit note, after which the job can be invoiced again', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);
    Carbon::setTestNow('2026-12-16 10:00:00');

    $credit = $this->postJson("/api/invoices/{$invoice->id}/cancel")->assertCreated()
        ->assertJsonPath('data.number', '2026-0002')
        ->assertJsonPath('data.status', 'issued')
        ->assertJsonPath('data.issued_on', '2026-12-16')
        ->assertJsonPath('data.service_from', '2026-12-14')
        ->assertJsonPath('data.credit_note_for', ['id' => $invoice->id, 'number' => '2026-0001', 'issued_on' => '2026-12-14'])
        ->assertJsonPath('data.cancelled_by', null)
        ->assertJsonPath('data.gross', 199.02)
        ->assertJsonPath('data.job', null)
        ->assertJsonCount(count(invoiceLines()), 'data.lines')
        ->json('data');
    $this->getJson("/api/invoices/{$invoice->id}")
        ->assertJsonPath('data.status', 'cancelled')
        ->assertJsonPath('data.cancelled_by', ['id' => $credit['id'], 'number' => '2026-0002'])
        ->assertJsonPath('data.credit_note_for', null);

    // Neither can be cancelled again, nor paid; a credit note isn't overdue.
    $this->postJson("/api/invoices/{$invoice->id}/cancel")->assertConflict();
    $this->postJson("/api/invoices/{$credit['id']}/cancel")->assertConflict();
    $this->putJson("/api/invoices/{$invoice->id}/payment", ['paid_on' => '2026-12-20'])->assertConflict();
    $this->putJson("/api/invoices/{$credit['id']}/payment", ['paid_on' => '2026-12-20'])->assertConflict();
    Carbon::setTestNow('2027-02-01 10:00:00');
    $this->getJson("/api/invoices/{$credit['id']}")->assertJsonPath('data.overdue', false);
    $this->getJson("/api/invoices/{$invoice->id}")->assertJsonPath('data.overdue', false);
    $this->getJson('/api/invoices?status=cancelled')->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $invoice->id);

    // The job gets a new invoice to put right what was wrong.
    $new = $this->postJson("/api/jobs/{$invoice->work_order_id}/invoice")->assertCreated()->json('data.id');
    expect($new)->not->toBe($invoice->id);
    $this->postJson("/api/jobs/{$invoice->work_order_id}/invoice")->assertOk()->assertJsonPath('data.id', $new);
});

it('keeps a job and its customer while it has a cancelled invoice', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);
    $this->postJson("/api/invoices/{$invoice->id}/cancel")->assertCreated();
    $job = $invoice->workOrder;
    $other = Site::factory()->for(Customer::factory()->for($office->company))->create();

    $this->deleteJson("/api/jobs/{$job->id}")->assertConflict();
    $this->putJson("/api/jobs/{$job->id}", ['title' => $job->title, 'status' => 'done', 'assignee_ids' => [], 'customer_id' => $other->customer_id, 'site_id' => $other->id])
        ->assertConflict();
    expect($job->fresh()->customer_id)->toBe($invoice->customer_id);
});

it('cancels a paid invoice too, but not a draft, and not for workers', function () {
    $office = member(Role::Office);
    $paid = issuedInvoice($office);
    $this->putJson("/api/invoices/{$paid->id}/payment", ['paid_on' => '2026-12-14'])->assertOk();
    $draft = Invoice::startFor(invoiceJob($office));

    $this->postJson("/api/invoices/{$draft->id}/cancel")->assertConflict();
    $this->postJson("/api/invoices/{$paid->id}/cancel")->assertCreated();
    expect($paid->fresh())->status->toBe(InvoiceStatus::Cancelled)
        ->paid_on->toDateString()->toBe('2026-12-14');

    $other = issuedInvoice($office);
    member(Role::Worker, $office->company);
    $this->postJson("/api/invoices/{$other->id}/cancel")->assertForbidden();
});

it('makes the credit note\'s PDF, with negative amounts and the invoice it cancels', function () {
    $office = member(Role::Office);
    $invoice = issuedInvoice($office);
    $credit = $this->postJson("/api/invoices/{$invoice->id}/cancel")->json('data.id');
    $parse = fn (string $pdf) => (new Parser)->parseContent($pdf)->getText();

    $text = $parse($this->get("/api/invoices/{$credit}/pdf?locale=de")
        ->assertOk()
        ->assertDownload('stornorechnung-2026-0002.pdf')
        ->getContent());
    expect($text)->toContain('Stornorechnung 2026-0002', 'Storniert die Rechnung 2026-0001 vom 14.12.2026', '-124,44', '-199,02')
        ->not->toContain('Bitte überweisen');
    expect($parse($this->get("/api/invoices/{$credit}/pdf?locale=en")->getContent()))
        ->toContain('Credit note 2026-0002', 'Cancels invoice 2026-0001 of 12/14/2026', 'Total credited');
});

it('makes reverse charge invoices without VAT, naming both VAT IDs', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $id = $this->postJson("/api/jobs/{$job->id}/invoice")->assertJsonPath('data.vat_treatment', 'standard')->json('data.id');

    $this->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14', 'vat_treatment' => 'reverse_charge', 'lines' => invoiceLines()])
        ->assertOk()
        ->assertJsonPath('data.vat_treatment', 'reverse_charge')
        ->assertJsonPath('data.lines.*.vat_rate', [0, 0, 0])
        ->assertJsonPath('data.vat', 0)
        ->assertJsonPath('data.gross', 167.24);
    // Without vat_treatment, a change keeps it.
    $this->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14', 'lines' => invoiceLines()])
        ->assertJsonPath('data.vat_treatment', 'reverse_charge');

    $this->postJson("/api/invoices/{$id}/issue")->assertUnprocessable()->assertJsonValidationErrors(['vat_treatment']);
    $job->customer->update(['vat_id' => 'DE123456789']);
    $this->postJson("/api/invoices/{$id}/issue")->assertOk()->assertJsonPath('data.buyer.vat_id', 'DE123456789');

    $text = (new Parser)->parseContent((string) $this->get("/api/invoices/{$id}/pdf?locale=de")->getContent())->getText();
    expect($text)->toContain('Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG)', 'DE123456789');
});

it('starts a small business\'s invoices without VAT, and says why', function () {
    $owner = member(Role::Owner);
    $job = invoiceJob($owner);
    $this->putJson('/api/company', [...$owner->company->only(['name', 'country', 'currency', 'vat_rate']), 'small_business' => true])
        ->assertOk()
        ->assertJsonPath('data.small_business', true);

    $id = $this->postJson("/api/jobs/{$job->id}/invoice")
        ->assertJsonPath('data.vat_treatment', 'small_business')
        ->json('data.id');
    $this->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14', 'lines' => invoiceLines()])
        ->assertJsonPath('data.lines.*.vat_rate', [0, 0, 0])
        ->assertJsonPath('data.vat', 0);
    $this->postJson("/api/invoices/{$id}/issue")->assertOk();

    $text = (new Parser)->parseContent((string) $this->get("/api/invoices/{$id}/pdf?locale=en")->getContent())->getText();
    expect($text)->toContain('No VAT is charged: small business under section 19 UStG.');
});

it('makes down payment invoices, which the final invoice deducts with their VAT', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $fields = ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14'];

    $first = $this->postJson("/api/jobs/{$job->id}/invoice", ['partial' => true, 'locale' => 'en'])->assertCreated()
        ->assertJsonPath('data.partial', true)
        ->assertJsonPath('data.lines.0.description', "Down payment: {$job->title}")
        ->json('data.id');
    $this->putJson("/api/invoices/{$first}", [...$fields, 'lines' => [
        ['description' => 'Down payment', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => 500, 'vat_rate' => 19],
    ]])->assertOk();
    $this->postJson("/api/invoices/{$first}/issue")->assertOk()->assertJsonPath('data.number', '2026-0001');
    // Another one, still a draft, so not deducted.
    $second = $this->postJson("/api/jobs/{$job->id}/invoice", ['partial' => true])->assertCreated()->json('data.id');
    expect($second)->not->toBe($first);

    // The final invoice is the job's one invoice, as before.
    $final = $this->postJson("/api/jobs/{$job->id}/invoice")->assertCreated()->assertJsonPath('data.partial', false)->json('data.id');
    $this->postJson("/api/jobs/{$job->id}/invoice")->assertOk()->assertJsonPath('data.id', $final);
    $this->putJson("/api/invoices/{$final}", [...$fields, 'lines' => [
        ['description' => 'Labour', 'quantity' => 20, 'unit' => 'hour', 'unit_price' => 68, 'vat_rate' => 19],
    ]])->assertOk()
        ->assertJsonPath('data.prepayments', [['number' => '2026-0001', 'issued_on' => '2026-12-14', 'net' => 500, 'vat' => 95, 'gross' => 595]])
        ->assertJsonPath('data.prepaid', 595)
        ->assertJsonPath('data.amount_due', 1023.4);
    $this->postJson("/api/invoices/{$final}/issue")->assertOk()->assertJsonPath('data.number', '2026-0002');

    // Issued later, the second one isn't in the final invoice, which stays as it was issued.
    $this->putJson("/api/invoices/{$second}", [...$fields, 'lines' => [
        ['description' => 'Down payment', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => 100, 'vat_rate' => 19],
    ]])->assertOk();
    $this->postJson("/api/invoices/{$second}/issue")->assertOk();
    $this->getJson("/api/invoices/{$final}")->assertJsonPath('data.prepaid', 595)->assertJsonCount(1, 'data.prepayments');

    // A down payment the final invoice deducts can't be cancelled; the other one can.
    $this->postJson("/api/invoices/{$first}/cancel")->assertConflict();
    $this->postJson("/api/invoices/{$second}/cancel")->assertCreated();

    $parse = fn (string $id, string $locale) => (new Parser)->parseContent((string) $this->get("/api/invoices/{$id}/pdf?locale={$locale}")->getContent())->getText();
    expect($parse($first, 'de'))->toContain('Abschlagsrechnung 2026-0001');
    // Number::currency puts a non-breaking space before the euro sign, so the amounts go without it.
    expect($parse($final, 'de'))->toContain('Abzüglich Abschlagsrechnung 2026-0001 vom 14.12.2026 (netto 500,00', '95,00', '-595,00', 'Noch zu zahlen', '1.023,40')
        ->toContain('Bitte überweisen Sie 1.023,40');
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
    expect($text)->toContain('Rechnung 2026-0001', 'Hoffmann Bakery', 'Lindenstraße 12', '14.12.2026', '28.12.2026', 'Leistungsdatum')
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
