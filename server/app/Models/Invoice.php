<?php

namespace App\Models;

use App\Enums\InvoiceStatus;
use App\Enums\Unit;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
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
 * @property array<string, string|null>|null $seller
 * @property array<string, string|null>|null $buyer
 * @property CarbonImmutable $created_at
 * @property-read Company $company
 * @property-read Customer $customer
 * @property-read WorkOrder|null $workOrder
 * @property-read Collection<int, InvoiceLine> $lines
 */
#[Fillable(['title', 'currency'])]
class Invoice extends Model
{
    use HasUuids;

    protected function casts(): array
    {
        return [
            'status' => InvoiceStatus::class,
            'issued_on' => 'immutable_date',
            'due_on' => 'immutable_date',
            'paid_on' => 'immutable_date',
            'seller' => 'array',
            'buyer' => 'array',
            'created_at' => 'immutable_datetime',
        ];
    }

    /**
     * A draft invoice for [job]: a line for the time worked at the company's hourly rate, and a
     * line for each material, priced at 0 for the office to fill in. Line texts are in the
     * current language.
     */
    public static function startFor(WorkOrder $job): self
    {
        $company = $job->company;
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

        return DB::transaction(function () use ($job, $company, $lines) {
            $invoice = new self;
            $invoice->forceFill([
                'company_id' => $company->id,
                'customer_id' => $job->customer_id,
                'work_order_id' => $job->id,
                'status' => InvoiceStatus::Draft,
                'title' => $job->title,
                'currency' => $company->currency,
            ])->save();
            foreach ($lines as $position => $line) {
                $invoice->lines()->create([...$line, 'position' => $position]);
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

    /** @return HasMany<InvoiceLine, $this> */
    public function lines(): HasMany
    {
        return $this->hasMany(InvoiceLine::class)->orderBy('position');
    }

    /**
     * The net total, VAT per rate and the total to pay, as decimal strings.
     *
     * @return array{net: string, vat: string, gross: string, vat_rates: list<array{rate: string, net: string, vat: string}>}
     */
    public function totals(): array
    {
        /** @var array<string, array{rate: numeric-string, net: numeric-string}> $byRate */
        $byRate = [];
        foreach ($this->lines as $line) {
            $sum = $byRate[$line->vat_rate]['net'] ?? '0';
            $byRate[$line->vat_rate] = ['rate' => $line->vat_rate, 'net' => bcadd($sum, $line->net(), 2)];
        }
        usort($byRate, fn (array $a, array $b) => bccomp($b['rate'], $a['rate'], 2));

        $rates = [];
        $net = $vat = '0';
        foreach ($byRate as ['rate' => $rate, 'net' => $rateNet]) {
            $rateVat = bcround(bcdiv(bcmul($rateNet, $rate, 4), '100', 6), 2, RoundingMode::HalfAwayFromZero);
            $rates[] = ['rate' => $rate, 'net' => $rateNet, 'vat' => $rateVat];
            $net = bcadd($net, $rateNet, 2);
            $vat = bcadd($vat, $rateVat, 2);
        }

        return ['net' => $net, 'vat' => $vat, 'gross' => bcadd($net, $vat, 2), 'vat_rates' => $rates];
    }

    /**
     * Who the invoice is from: as it was when issued, or the company as it is now for a draft.
     *
     * @return array<string, string|null>
     */
    public function seller(): array
    {
        return $this->seller ?? $this->company->only([
            'name', 'street', 'postal_code', 'city', 'country', 'email', 'phone', 'vat_id', 'tax_number', 'iban', 'bic',
        ]);
    }

    /**
     * Who the invoice is to: as it was when issued, or the customer as they are now for a draft.
     *
     * @return array<string, string|null>
     */
    public function buyer(): array
    {
        return $this->buyer ?? $this->customer->only(['name', 'street', 'postal_code', 'city', 'country', 'email']);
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
        if (in_array(null, [$seller['street'], $seller['postal_code'], $seller['city']], true)
            || ($seller['vat_id'] === null && $seller['tax_number'] === null)) {
            $missing['company'] = 'The company needs its address and a VAT ID or tax number.';
        }
        if ($buyer['street'] === null) {
            $missing['customer'] = 'The customer needs a billing address.';
        }
        if ($this->lines->isEmpty()) {
            $missing['lines'] = 'The invoice needs at least one line.';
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
            $next = 1 + (int) self::query()
                ->where('company_id', $this->company_id)
                ->where('number', 'like', $today->year.'-%')
                ->pluck('number')
                ->map(fn (mixed $number) => is_string($number) ? (int) substr($number, 5) : 0)
                ->max();

            $this->number = sprintf('%d-%04d', $today->year, $next);
            $this->issued_on = $today;
            $this->due_on = $today->addDays($this->company->payment_days ?? 0);
            $this->seller = $this->seller();
            $this->buyer = $this->buyer();
            $this->status = InvoiceStatus::Issued;
            $this->save();

            return true;
        });
    }

    /** Issued, not paid, and the due date has passed. */
    public function isOverdue(CarbonImmutable $today): bool
    {
        return $this->status === InvoiceStatus::Issued && $this->due_on !== null && $this->due_on->lt($today->startOfDay());
    }
}
