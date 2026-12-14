<?php

namespace App\Services\EInvoices;

use App\Enums\VatTreatment;
use App\Models\Invoice;
use App\Models\InvoiceLine;
use Carbon\CarbonImmutable;

/**
 * An issued invoice as both e-invoice formats need it: the seller and buyer as they were when
 * it was issued, and lines, VAT and totals in EN 16931 terms.
 */
final readonly class EInvoiceData
{
    /**
     * @param  array<string, string|null>  $seller
     * @param  array<string, string|null>  $buyer
     * @param  list<array{description: string, quantity: string, unit: string, price: string, net: string, category: string, rate: string}>  $lines
     * @param  list<array{category: string, rate: string, net: string, vat: string, reason: string|null, reason_code: string|null}>  $rates
     */
    private function __construct(
        /** 380 for an invoice, 381 for a credit note, 326 for a down payment invoice. */
        public string $typeCode,
        public string $number,
        /**
         * Earlier invoices this one refers to (BG-3): the invoice a credit note cancels, or the
         * down payment invoices a final invoice deducts.
         *
         * @var list<array{number: string, issued_on: CarbonImmutable|null}>
         */
        public array $references,
        public CarbonImmutable $issuedOn,
        public CarbonImmutable $dueOn,
        public ?CarbonImmutable $serviceFrom,
        public ?CarbonImmutable $serviceUntil,
        public string $currency,
        public array $seller,
        public array $buyer,
        public string $buyerReference,
        public array $lines,
        public array $rates,
        public string $net,
        public string $vat,
        public string $gross,
        /**
         * Down payments already invoiced (BT-113), which the amount due leaves out.
         *
         * @var numeric-string
         */
        public string $prepaid,
        /** @var numeric-string */
        public string $due,
    ) {}

    public static function from(Invoice $invoice): self
    {
        $invoice->loadMissing(['lines', 'credits']);
        $totals = $invoice->totals();
        $buyer = $invoice->buyer();
        $category = fn (string $rate) => $invoice->vat_treatment->category() ?? self::category(is_numeric($rate) ? $rate : '0');
        // Reverse charge and small business invoices have to say why there's no VAT (BT-120).
        [$reason, $reasonCode] = match ($invoice->vat_treatment) {
            VatTreatment::ReverseCharge => ['Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG)', 'VATEX-EU-AE'],
            VatTreatment::SmallBusiness => ['Kleinunternehmer: keine Umsatzsteuer gemäß § 19 UStG', null],
            VatTreatment::Standard => [null, null],
        };

        return new self(
            // A credit note has the same amounts as the invoice it cancels; the type says they
            // go the other way.
            typeCode: match (true) {
                $invoice->credits !== null => '381',
                $invoice->partial => '326',
                default => '380',
            },
            number: (string) $invoice->number,
            references: $invoice->credits !== null
                ? [['number' => (string) $invoice->credits->number, 'issued_on' => $invoice->credits->issued_on]]
                : array_map(fn (array $payment) => [
                    'number' => $payment['number'],
                    'issued_on' => CarbonImmutable::parse($payment['issued_on']),
                ], $invoice->prepayments()),
            issuedOn: $invoice->issued_on ?? throw new \LogicException('Only issued invoices are e-invoices.'),
            dueOn: $invoice->due_on ?? $invoice->issued_on,
            serviceFrom: $invoice->service_from,
            serviceUntil: $invoice->service_until,
            currency: $invoice->currency,
            seller: $invoice->seller(),
            buyer: $buyer,
            // E-invoices need one. Public bodies give a Leitweg-ID; businesses rarely give
            // anything, so the invoice number stands in.
            buyerReference: $buyer['buyer_reference'] ?? (string) $invoice->number,
            lines: array_values($invoice->lines->map(function (InvoiceLine $line) use ($category) {
                // EN 16931 doesn't allow a negative price, so a discount line has a negative
                // quantity instead; the amount stays the same.
                $negative = bccomp($line->unit_price, '0', 2) < 0;

                return [
                    'description' => $line->description,
                    'quantity' => $negative ? bcmul($line->quantity, '-1', 3) : $line->quantity,
                    'unit' => $line->unit->code(),
                    'price' => $negative ? bcmul($line->unit_price, '-1', 2) : $line->unit_price,
                    'net' => $line->net(),
                    'category' => $category($line->vat_rate),
                    'rate' => $line->vat_rate,
                ];
            })->all()),
            rates: array_map(fn (array $rate) => [
                'category' => $category($rate['rate']),
                'rate' => $rate['rate'],
                'net' => $rate['net'],
                'vat' => $rate['vat'],
                'reason' => $reason,
                'reason_code' => $reasonCode,
            ], $totals['vat_rates']),
            net: $totals['net'],
            vat: $totals['vat'],
            gross: $totals['gross'],
            prepaid: $invoice->prepaid(),
            due: bcsub($totals['gross'], $invoice->prepaid(), 2),
        );
    }

    /**
     * What's missing for an e-invoice, beyond what issuing needs, as it was when the invoice
     * was issued; by field, like validation errors.
     *
     * @return array<string, string>
     */
    public static function missing(Invoice $invoice, bool $peppol): array
    {
        $seller = $invoice->seller();
        $buyer = $invoice->buyer();
        $missing = [];
        // Invoices issued before issuing asked for these.
        if (($seller['email'] ?? null) === null || ($seller['phone'] ?? null) === null || ($seller['iban'] ?? null) === null) {
            $missing['company'] = 'The company had no email address, phone number or IBAN when this invoice was issued.';
        }
        if (($buyer['email'] ?? null) === null) {
            $missing['customer'] = 'The customer had no email address when this invoice was issued.';
        }
        if ($peppol && (($seller['peppol_id'] ?? null) === null || ($buyer['peppol_id'] ?? null) === null)) {
            $missing['peppol_id'] = 'Peppol needs the Peppol ID of both the company and the customer, as they were when this invoice was issued.';
        }

        return $missing;
    }

    /**
     * Standard rate (S) or zero rated (Z).
     *
     * @param  numeric-string  $rate
     */
    private static function category(string $rate): string
    {
        return bccomp($rate, '0', 2) > 0 ? 'S' : 'Z';
    }
}
