<?php

use App\Enums\JobStatus;
use App\Enums\Role;
use App\Models\Customer;
use App\Models\Quote;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Carbon;
use Smalot\PdfParser\Parser;

function quoteSite(User $user): Site
{
    $customer = Customer::factory()->for($user->company)->create([
        'name' => 'Greta Schulz', 'street' => 'Birkenweg 7', 'postal_code' => '14167', 'city' => 'Berlin', 'country' => 'DE',
    ]);

    return Site::factory()->for($customer)->create(['name' => 'Garden', 'street' => 'Birkenweg 7', 'city' => 'Berlin']);
}

/** The fields of a quote with two lines: 6 spotlights at 39.90 and 6 hours at 68. */
function quoteFields(Site $site, array $overrides = []): array
{
    return [
        'customer_id' => $site->customer_id,
        'site_id' => $site->id,
        'title' => 'Garden lighting',
        'currency' => 'EUR',
        'valid_until' => '2027-01-13',
        'lines' => [
            ['description' => 'Garden spotlight', 'quantity' => 6, 'unit' => 'piece', 'unit_price' => 39.9, 'vat_rate' => 19],
            ['description' => 'Installation', 'quantity' => 6, 'unit' => 'hour', 'unit_price' => 68, 'vat_rate' => 19],
        ],
        ...$overrides,
    ];
}

/** A quote of [office]'s company, sent. */
function sentQuote(User $office): Quote
{
    $id = test()->postJson('/api/quotes', quoteFields(quoteSite($office)))->assertCreated()->json('data.id');
    test()->postJson("/api/quotes/{$id}/send")->assertOk();

    return Quote::findOrFail($id);
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 10:00:00'));

it('writes a draft quote for a customer\'s site', function () {
    $office = member(Role::Office);
    $site = quoteSite($office);

    $this->postJson('/api/quotes', quoteFields($site))
        ->assertCreated()
        ->assertJsonPath('data.status', 'draft')
        ->assertJsonPath('data.number', null)
        ->assertJsonPath('data.customer.name', 'Greta Schulz')
        ->assertJsonPath('data.site.name', 'Garden')
        ->assertJsonPath('data.valid_until', '2027-01-13')
        ->assertJsonPath('data.job', null)
        ->assertJsonPath('data.lines.0.net', 239.4)
        ->assertJsonPath('data.net', 647.4)
        ->assertJsonPath('data.vat', 123.01)
        ->assertJsonPath('data.gross', 770.41);

    expect(Quote::sole()->company_id)->toBe($office->company_id);
});

it('checks the quote, its site belonging to its customer', function () {
    $office = member(Role::Office);
    $site = quoteSite($office);
    $otherSite = quoteSite($office);
    $theirs = quoteSite(User::factory()->role(Role::Owner)->create());

    $this->postJson('/api/quotes', quoteFields($site, ['site_id' => $otherSite->id, 'valid_until' => 'soon', 'lines' => []]))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['site_id', 'valid_until', 'lines']);
    $this->postJson('/api/quotes', quoteFields($theirs))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['customer_id', 'site_id']);
});

it('changes a draft, but not a sent quote', function () {
    $office = member(Role::Office);
    $site = quoteSite($office);
    $id = $this->postJson('/api/quotes', quoteFields($site))->json('data.id');

    $this->putJson("/api/quotes/{$id}", quoteFields($site, ['title' => 'Garden lights', 'currency' => 'CHF']))
        ->assertOk()
        ->assertJsonPath('data.title', 'Garden lights')
        ->assertJsonPath('data.currency', 'CHF');

    $this->postJson("/api/quotes/{$id}/send")->assertOk();
    $this->putJson("/api/quotes/{$id}", quoteFields($site))->assertConflict();
    $this->deleteJson("/api/quotes/{$id}")->assertConflict();
});

it('numbers quotes when they\'re sent, in their own series', function () {
    $office = member(Role::Office);
    $first = sentQuote($office);
    Carbon::setTestNow('2026-12-14 23:30:00'); // The next day in Berlin.
    $second = sentQuote($office);

    expect($first->number)->toBe('2026-0001')
        ->and($first->sent_on->toDateString())->toBe('2026-12-14')
        ->and($second->number)->toBe('2026-0002')
        ->and($second->sent_on->toDateString())->toBe('2026-12-15');
    $this->postJson("/api/quotes/{$first->id}/send")->assertConflict();
});

it('makes the job when the customer accepts, once', function () {
    $office = member(Role::Office);
    $quote = sentQuote($office);

    $response = $this->postJson("/api/quotes/{$quote->id}/accept")
        ->assertOk()
        ->assertJsonPath('data.status', 'accepted')
        ->assertJsonPath('data.job.title', 'Garden lighting');

    $job = WorkOrder::findOrFail($response->json('data.job.id'));
    expect($job->status)->toBe(JobStatus::Planned)
        ->and($job->starts_at)->toBeNull()
        ->and($job->customer_id)->toBe($quote->customer_id)
        ->and($job->site_id)->toBe($quote->site_id)
        ->and($job->company_id)->toBe($office->company_id);

    $this->postJson("/api/quotes/{$quote->id}/accept")->assertConflict();
    $this->postJson("/api/quotes/{$quote->id}/decline")->assertConflict();
    expect(WorkOrder::count())->toBe(1);
});

it('accepts a quote once, even when two requests accept it at the same moment', function () {
    $office = member(Role::Office);
    $quote = sentQuote($office);
    // Both requests loaded the quote before either accepted it.
    $first = Quote::with('company')->findOrFail($quote->id);
    $second = Quote::with('company')->findOrFail($quote->id);

    expect($first->accept())->not->toBeNull()
        ->and($second->accept())->toBeNull()
        ->and(WorkOrder::count())->toBe(1);
});

it('records a declined quote, and accepts only sent ones', function () {
    $office = member(Role::Office);
    $quote = sentQuote($office);
    $draft = $this->postJson('/api/quotes', quoteFields(quoteSite($office)))->json('data.id');

    $this->postJson("/api/quotes/{$quote->id}/decline")->assertOk()->assertJsonPath('data.status', 'declined');
    $this->postJson("/api/quotes/{$quote->id}/accept")->assertConflict();
    $this->postJson("/api/quotes/{$draft}/accept")->assertConflict();
    expect(WorkOrder::count())->toBe(0);
});

it('reopens a declined quote when the customer changes their mind', function () {
    $office = member(Role::Office);
    $quote = sentQuote($office);

    $this->postJson("/api/quotes/{$quote->id}/reopen")->assertConflict();
    $this->postJson("/api/quotes/{$quote->id}/decline")->assertOk();
    $this->postJson("/api/quotes/{$quote->id}/reopen")->assertOk()
        ->assertJsonPath('data.status', 'sent')
        ->assertJsonPath('data.number', $quote->number);
    $this->postJson("/api/quotes/{$quote->id}/accept")->assertOk()->assertJsonPath('data.status', 'accepted');
    $this->postJson("/api/quotes/{$quote->id}/reopen")->assertConflict();

    member(Role::Worker, $office->company);
    $this->postJson("/api/quotes/{$quote->id}/reopen")->assertForbidden();
});

it('starts the job\'s invoice from the quote\'s lines and currency', function () {
    $office = member(Role::Office);
    $quote = sentQuote($office);
    $quote->update(['currency' => 'CHF']);
    $jobId = $this->postJson("/api/quotes/{$quote->id}/accept")->json('data.job.id');

    $this->postJson("/api/jobs/{$jobId}/invoice")
        ->assertCreated()
        ->assertJsonPath('data.currency', 'CHF')
        ->assertJsonCount(2, 'data.lines')
        ->assertJsonPath('data.lines.0.description', 'Garden spotlight')
        ->assertJsonPath('data.lines.0.unit_price', 39.9)
        ->assertJsonPath('data.lines.1.unit', 'hour')
        ->assertJsonPath('data.gross', 770.41);
});

it('keeps quotes from workers and other companies', function () {
    $theirs = sentQuote(member(Role::Owner));
    $worker = member(Role::Worker);

    $this->getJson('/api/quotes')->assertForbidden();
    $this->postJson('/api/quotes', quoteFields(quoteSite($worker)))->assertForbidden();

    member(Role::Office);
    $this->getJson("/api/quotes/{$theirs->id}")->assertNotFound();
    $this->postJson("/api/quotes/{$theirs->id}/accept")->assertNotFound();
});

it('lists the company\'s quotes, newest first, by status', function () {
    $office = member(Role::Office);
    $sent = sentQuote($office);
    Carbon::setTestNow('2026-12-14 11:00:00');
    $draft = $this->postJson('/api/quotes', quoteFields(quoteSite($office)))->json('data.id');

    $this->getJson('/api/quotes')->assertJsonCount(2, 'data')
        ->assertJsonPath('data.0.id', $draft)
        ->assertJsonPath('data.1.id', $sent->id);
    $this->getJson('/api/quotes?status=sent')->assertJsonCount(1, 'data')->assertJsonPath('data.0.number', '2026-0001');
});

it('keeps customers, sites and jobs that quotes belong to', function () {
    $office = member(Role::Office);
    $quote = sentQuote($office);
    $jobId = $this->postJson("/api/quotes/{$quote->id}/accept")->json('data.job.id');
    $other = quoteSite($office);

    $this->deleteJson("/api/sites/{$quote->site_id}")->assertConflict();
    $this->deleteJson("/api/customers/{$quote->customer_id}")->assertConflict();
    $this->deleteJson("/api/jobs/{$jobId}")->assertConflict();
    $this->putJson("/api/jobs/{$jobId}", ['title' => 'Garden lighting', 'status' => 'planned', 'assignee_ids' => [], 'customer_id' => $other->customer_id, 'site_id' => $other->id])
        ->assertConflict();

    $draftSite = quoteSite($office);
    $this->postJson('/api/quotes', quoteFields($draftSite))->assertCreated();
    $this->deleteJson("/api/customers/{$draftSite->customer_id}")->assertConflict();
});

it('makes the PDF, marking drafts as such', function () {
    $office = member(Role::Office);
    $office->company->update(['name' => 'Lindqvist Electrical', 'vat_id' => 'DE999999999']);
    $quote = sentQuote($office);
    $parse = fn (string $pdf) => (new Parser)->parseContent($pdf)->getText();

    $text = $parse($this->get("/api/quotes/{$quote->id}/pdf?locale=de")
        ->assertOk()
        ->assertDownload('angebot-2026-0001.pdf')
        ->getContent());
    expect($text)->toContain('Angebot 2026-0001', 'Greta Schulz', 'Gültig bis', '13.01.2027', 'Garden, Birkenweg 7, Berlin')
        ->toContain('6 Std.', '239,40', 'Gesamtbetrag', '770,41', 'DE999999999')
        ->not->toContain('Rechnung', 'Entwurf');

    $draft = $this->postJson('/api/quotes', quoteFields(quoteSite($office)))->json('data.id');
    expect($parse($this->get("/api/quotes/{$draft}/pdf?locale=en")->assertOk()->getContent()))
        ->toContain('Draft – not sent yet', 'Total');
});
