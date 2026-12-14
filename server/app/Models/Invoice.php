<?php

namespace App\Models;

use App\Enums\InvoiceStatus;
use App\Enums\Unit;
use App\Enums\VatTreatment;
use App\Models\Concerns\HasDocumentTotals;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Facades\DB;
use RoundingMode;

/**
 * An invoice to a customer, usually for a job. Amounts are net per line, with VAT added per rate.
 *
 * @property string $company_id
 * @property string $customer_id
 * @property string|null $work_order_id
 * @property InvoiceStatus $status
 * @property string|null $number
 * @property string $title
 * @property string $currency
 * @property CarbonImmutable|null $issued_on
 * @property CarbonImmutable|null $due_on
 * @property CarbonImmutable|null $paid_on
 * @property CarbonImmutable|null $service_from
 * @property CarbonImmutable|null $service_until
 * @property array<string, string|null>|null $seller
 * @property array<string, string|null>|null $buyer
 * @property string|null $credits_id
 * @property VatTreatment $vat_treatment
 * @property bool $partial
 * @property list<array{number: string, issued_on: string, net: numeric-string, vat: numeric-string, gross: numeric-string}>|null $prepayments
 * @property CarbonImmutable $created_at
 * @property-read Company $company
 * @property-read Customer $customer
 * @property-read WorkOrder|null $workOrder
 * @property-read Collection<int, InvoiceLine> $lines
 * @property-read Invoice|null $credits
 * @property-read Invoice|null $creditNote
 * @property-read Collection<int, Invoice> $downPayments
 */
#[Fillable(['title', 'currency', 'service_from', 'service_until', 'vat_treatment', 'partial', 'prepayments'])]
class Invoice extends Model
{
    use HasDocumentTotals, HasUuids;

    protected function casts(): array
    {
        return [
            'status' => InvoiceStatus::class,
            'vat_treatment' => VatTreatment::class,
            'issued_on' => 'immutable_date',
            'due_on' => 'immutable_date',
            'paid_on' => 'immutable_date',
            'service_from' => 'immutable_date',
            'service_until' => 'immutable_date',
            'seller' => 'array',
            'buyer' => 'array',
            'partial' => 'boolean',
            'prepayments' => 'array',
            'created_at' => 'immutable_datetime',
        ];
    }

    /**
     * A draft invoice for [job]. For a job from a quote, the quote's lines and prices; otherwise a
     * line for the time worked at the company's hourly rate, and a line for each material, priced
     * at 0 for the office to fill in. Line texts are in the current language.
     */
    public static function startFor(WorkOrder $job): self
    {
        $company = $job->company;
        if ($quote = $job->quote) {
            return self::start($job, $quote->currency, array_values($quote->lines->map(fn (QuoteLine $line) => $line->only([
                'description', 'quantity', 'unit', 'unit_price', 'vat_rate',
            ]))->all()));
        }
        $vatRate = $company->vat_rate ?? '0';
        $minutes = $job->timeEntries->sum(fn (TimeEntry $entry) => $entry->ended_at === null ? 0 : (int) $entry->started_at->diffInMinutes($entry->ended_at));

        $lines = [];
        if ($minutes > 0) {
            $lines[] = [
                'description' => __('invoices.labour', ['job' => $job->title]),
                'quantity' => bcround(bcdiv((string) $minutes, '60', 5), 2, RoundingMode::HalfAwayFromZero),
                'unit' => Unit::Hour,
                'unit_price' => $company->hourly_rate ?? '0',
                'vat_rate' => $vatRate,
            ];
        }
        foreach ($job->materials as $material) {
            $lines[] = [
                'description' => $material->description,
                'quantity' => $material->quantity,
                'unit' => $material->unit,
                'unit_price' => '0',
                'vat_rate' => $vatRate,
            ];
        }

        return self::start($job, $company->currency, $lines);
    }

    /**
     * When the job's work was done, in the company's time zone: the days of its finished time
     * entries, or else when it was planned. Until is null for a single day.
     *
     * @return array{0: string|null, 1: string|null}
     */
    private static function serviceDates(WorkOrder $job): array
    {
        $timezone = $job->company->timezone;
        $days = $job->timeEntries
            ->filter(fn (TimeEntry $entry) => $entry->ended_at !== null)
            ->flatMap(fn (TimeEntry $entry) => [$entry->started_at, $entry->ended_at]);
        if ($days->isEmpty() && $job->starts_at !== null) {
            $days = collect([$job->starts_at, $job->ends_at ?? $job->starts_at]);
        }
        $days = $days->map(fn (?CarbonImmutable $moment) => $moment?->setTimezone($timezone)->toDateString())->filter();
        if ($days->isEmpty()) {
            return [null, null];
        }
        $from = (string) $days->min();
        $until = (string) $days->max();

        return [$from, $from === $until ? null : $until];
    }

    /**
     * A draft down payment invoice (Abschlagsrechnung) for [job], with one line at 0 for the
     * office to fill in. A job can have any number; its final invoice deducts the issued ones.
     */
    public static function startPartialFor(WorkOrder $job): self
    {
        return self::start($job, $job->company->currency, [[
            'description' => __('invoices.down_payment_line', ['job' => $job->title]),
            'quantity' => '1',
            'unit' => Unit::Piece,
            'unit_price' => '0',
            'vat_rate' => $job->company->vat_rate ?? '0',
        ]], partial: true);
    }

    /** @param  list<array<string, mixed>>  $lines */
    private static function start(WorkOrder $job, string $currency, array $lines, bool $partial = false): self
    {
        return DB::transaction(function () use ($job, $currency, $lines, $partial) {
            $invoice = new self;
            $invoice->partial = $partial;
            [$from, $until] = self::serviceDates($job);
            $smallBusiness = $job->company->small_business;
            $invoice->forceFill([
                'vat_treatment' => $smallBusiness ? VatTreatment::SmallBusiness : VatTreatment::Standard,
                'service_from' => $from,
                'service_until' => $until,
                'company_id' => $job->company_id,
                'customer_id' => $job->customer_id,
                'work_order_id' => $job->id,
                'status' => InvoiceStatus::Draft,
                'title' => $job->title,
                'currency' => $currency,
            ])->save();
            foreach ($lines as $position => $line) {
                $invoice->lines()->create([...$line, ...($smallBusiness ? ['vat_rate' => '0'] : []), 'position' => $position]);
            }

            return $invoice;
        });
    }

    /** @return BelongsTo<Company, $this> */
    public function company(): BelongsTo
    {
        return $this->belongsTo(Company::class);
    }

    /** @return BelongsTo<Customer, $this> */
    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    /** @return BelongsTo<WorkOrder, $this> */
    public function workOrder(): BelongsTo
    {
        return $this->belongsTo(WorkOrder::class);
    }

    /**
     * For a credit note, the invoice it cancels.
     *
     * @return BelongsTo<Invoice, $this>
     */
    public function credits(): BelongsTo
    {
        return $this->belongsTo(Invoice::class, 'credits_id');
    }

    /**
     * The credit note that cancelled this invoice.
     *
     * @return HasOne<Invoice, $this>
     */
    public function creditNote(): HasOne
    {
        return $this->hasOne(Invoice::class, 'credits_id');
    }

    /**
     * The job's issued down payment invoices that aren't cancelled, which its final invoice
     * deducts.
     *
     * @return HasMany<Invoice, $this>
     */
    public function downPayments(): HasMany
    {
        return $this->hasMany(Invoice::class, 'work_order_id', 'work_order_id')
            ->where('partial', true)
            ->whereNull('credits_id')
            ->whereIn('status', [InvoiceStatus::Issued, InvoiceStatus::Paid])
            ->orderBy('number');
    }

    /** @return HasMany<InvoiceLine, $this> */
    public function lines(): HasMany
    {
        return $this->hasMany(InvoiceLine::class)->orderBy('position');
    }

    /**
     * Who the invoice is from: as it was when issued, or the company as it is now for a draft.
     *
     * @return array<string, string|null>
     */
    public function seller(): array
    {
        return $this->seller ?? $this->company->only([
            'name', 'street', 'postal_code', 'city', 'country', 'email', 'phone', 'vat_id', 'tax_number', 'iban', 'bic', 'peppol_id',
        ]);
    }

    /**
     * Who the invoice is to: as it was when issued, or the customer as they are now for a draft.
     *
     * @return array<string, string|null>
     */
    public function buyer(): array
    {
        return $this->buyer ?? $this->customer->only([
            'name', 'street', 'postal_code', 'city', 'country', 'email', 'vat_id', 'buyer_reference', 'peppol_id',
        ]);
    }

    /**
     * What's missing before the invoice can be issued, by what it's missing from: `company`,
     * `customer` or `lines`.
     *
     * @return array<string, string>
     */
    public function missingForIssue(): array
    {
        $seller = $this->seller();
        $buyer = $this->buyer();
        $missing = [];
        // Email, phone and IBAN as well, as every invoice can then be sent as an e-invoice.
        if (in_array(null, [$seller['street'], $seller['postal_code'], $seller['city'], $seller['email'], $seller['phone'], $seller['iban']], true)
            || ($seller['vat_id'] === null && $seller['tax_number'] === null)) {
            $missing['company'] = 'The company needs its address, a VAT ID or tax number, an email address, a phone number and an IBAN.';
        }
        if ($buyer['street'] === null) {
            $missing['customer'] = 'The customer needs a billing address.';
        }
        if ($this->lines->isEmpty()) {
            $missing['lines'] = 'The invoice needs at least one line.';
        }
        if ($this->service_from === null) {
            $missing['service_from'] = 'The invoice needs the date of the work.';
        }
        // The reverse charge invoice has to name both VAT IDs.
        if ($this->vat_treatment === VatTreatment::ReverseCharge && ($seller['vat_id'] === null || ($buyer['vat_id'] ?? null) === null)) {
            $missing['vat_treatment'] = 'Reverse charge needs the VAT ID of the company and of the customer.';
        }

        return $missing;
    }

    /**
     * Locks the invoice's row until the transaction ends, and says whether it's still a draft
     * there. Call it inside a transaction, so a request that comes in at the same moment and
     * issues it can't slip in between the check and the change.
     */
    public function lockDraft(): bool
    {
        return self::query()->whereKey($this->id)->lockForUpdate()->first(['id', 'status'])?->status === InvoiceStatus::Draft;
    }

    /**
     * Gives the invoice the next number of the year, dates it and keeps who it's from and to.
     * Numbers run without gaps per company and year, such as 2026-0001. False if it was issued
     * already, by another request.
     */
    public function issue(CarbonImmutable $today): bool
    {
        return DB::transaction(function () use ($today) {
            // One at a time per company, so two invoices never get the same number.
            Company::query()->whereKey($this->company_id)->lockForUpdate()->first();
            if (! $this->lockDraft()) {
                return false;
            }
            $this->number = $this->nextNumber($today->year);
            $this->issued_on = $today;
            $this->due_on = $today->addDays($this->company->payment_days ?? 0);
            $this->seller = $this->seller();
            $this->buyer = $this->buyer();
            $this->prepayments = $this->partial ? null : $this->prepayments();
            $this->status = InvoiceStatus::Issued;
            $this->save();

            return true;
        });
    }

    /**
     * The down payments a final invoice deducts: as they were when it was issued, or, for a
     * draft, the job's issued down payment invoices that aren't cancelled.
     *
     * @return list<array{number: string, issued_on: string, net: numeric-string, vat: numeric-string, gross: numeric-string}>
     */
    public function prepayments(): array
    {
        if ($this->status !== InvoiceStatus::Draft || $this->partial || $this->work_order_id === null) {
            return $this->prepayments ?? [];
        }

        /** @var list<array{number: string, issued_on: string, net: numeric-string, vat: numeric-string, gross: numeric-string}> $payments */
        $payments = array_values($this->downPayments->map(function (self $partial) {
            $totals = $partial->totals();

            return [
                'number' => (string) $partial->number,
                'issued_on' => (string) $partial->issued_on?->toDateString(),
                'net' => $totals['net'],
                'vat' => $totals['vat'],
                'gross' => $totals['gross'],
            ];
        })->all());

        return $payments;
    }

    /**
     * What the down payments came to, with VAT.
     *
     * @return numeric-string
     */
    public function prepaid(): string
    {
        return array_reduce($this->prepayments(), fn (string $sum, array $payment) => bcadd($sum, $payment['gross'], 2), '0.00');
    }

    /**
     * Cancels an issued or paid invoice with a credit note: a new document with the next number
     * and today's date, with the same lines, parties and service dates, that names this invoice.
     * This invoice becomes cancelled, and its job can have a new one. Null if it can't be
     * cancelled (any more).
     */
    public function cancel(CarbonImmutable $today): ?self
    {
        return DB::transaction(function () use ($today) {
            // One at a time per company, so two documents never get the same number.
            Company::query()->whereKey($this->company_id)->lockForUpdate()->first();
            $locked = self::query()->whereKey($this->id)->lockForUpdate()->first(['id', 'status', 'credits_id']);
            if ($locked === null || $locked->credits_id !== null
                || ! in_array($locked->status, [InvoiceStatus::Issued, InvoiceStatus::Paid], true)
                || $this->deductedByFinalInvoice()) {
                return null;
            }

            $credit = new self([
                'vat_treatment' => $this->vat_treatment,
                'partial' => $this->partial,
                'prepayments' => $this->prepayments,
                'title' => $this->title,
                'currency' => $this->currency,
                'service_from' => $this->service_from,
                'service_until' => $this->service_until,
            ]);
            $credit->company_id = $this->company_id;
            $credit->customer_id = $this->customer_id;
            $credit->credits_id = $this->id;
            $credit->status = InvoiceStatus::Issued;
            $credit->number = $this->nextNumber($today->year);
            $credit->issued_on = $today;
            $credit->due_on = $today;
            $credit->seller = $this->seller;
            $credit->buyer = $this->buyer;
            $credit->save();
            foreach ($this->lines as $line) {
                $credit->lines()->create($line->only(['position', 'description', 'quantity', 'unit', 'unit_price', 'vat_rate']));
            }

            $this->status = InvoiceStatus::Cancelled;
            $this->save();

            return $credit;
        });
    }

    /** A down payment invoice that an issued final invoice, not cancelled, already deducts. */
    private function deductedByFinalInvoice(): bool
    {
        return $this->partial && self::query()
            ->where('work_order_id', $this->work_order_id)
            ->where('partial', false)
            ->whereNull('credits_id')
            ->whereIn('status', [InvoiceStatus::Issued, InvoiceStatus::Paid])
            ->whereJsonContains('prepayments', [['number' => $this->number]])
            ->exists();
    }

    /** Issued, not paid, and the due date has passed. A credit note is never overdue. */
    public function isOverdue(CarbonImmutable $today): bool
    {
        return $this->status === InvoiceStatus::Issued && $this->credits_id === null
            && $this->due_on !== null && $this->due_on->lt($today->startOfDay());
    }
}
