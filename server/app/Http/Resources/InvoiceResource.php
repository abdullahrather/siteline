<?php

namespace App\Http\Resources;

use App\Models\Invoice;
use App\Models\InvoiceLine;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Invoice */
class InvoiceResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        $totals = $this->totals();
        $seller = $this->seller();
        $buyer = $this->buyer();

        return [
            'id' => $this->id,
            'status' => $this->status,
            // Issued, not paid, and past the due date in the company's time zone.
            'overdue' => $this->isOverdue(CarbonImmutable::now($this->company->timezone)),
            'number' => $this->number,
            'title' => $this->title,
            'currency' => $this->currency,
            'customer' => ['id' => $this->customer->id, 'name' => $this->customer->name],
            'job' => $this->workOrder === null ? null : ['id' => $this->workOrder->id, 'title' => $this->workOrder->title],
            'issued_on' => $this->issued_on?->toDateString(),
            'due_on' => $this->due_on?->toDateString(),
            'paid_on' => $this->paid_on?->toDateString(),
            'service_from' => $this->service_from?->toDateString(),
            'service_until' => $this->service_until?->toDateString(),
            'vat_treatment' => $this->vat_treatment,
            // A down payment invoice (Abschlagsrechnung).
            'partial' => $this->partial,
            // On a final invoice: the down payments it deducts, and what's left to pay.
            'prepayments' => collect($this->prepayments())->map(fn (array $payment) => [
                'number' => (string) $payment['number'],
                'issued_on' => (string) $payment['issued_on'],
                'net' => (float) $payment['net'],
                'vat' => (float) $payment['vat'],
                'gross' => (float) $payment['gross'],
            ])->values(),
            'prepaid' => (float) $this->prepaid(),
            'amount_due' => (float) bcsub($totals['gross'], $this->prepaid(), 2),
            // A credit note: the invoice it cancels.
            'credit_note_for' => $this->credits === null ? null : [
                'id' => $this->credits->id,
                'number' => (string) $this->credits->number,
                'issued_on' => $this->credits->issued_on?->toDateString(),
            ],
            // A cancelled invoice: the credit note that cancelled it.
            'cancelled_by' => $this->creditNote === null ? null : ['id' => $this->creditNote->id, 'number' => (string) $this->creditNote->number],
            'seller' => [
                'name' => (string) $seller['name'],
                'street' => $seller['street'] ?? null,
                'postal_code' => $seller['postal_code'] ?? null,
                'city' => $seller['city'] ?? null,
                'country' => $seller['country'] ?? null,
                'vat_id' => $seller['vat_id'] ?? null,
                'tax_number' => $seller['tax_number'] ?? null,
                'iban' => $seller['iban'] ?? null,
                'bic' => $seller['bic'] ?? null,
            ],
            'buyer' => [
                'name' => (string) $buyer['name'],
                'street' => $buyer['street'] ?? null,
                'postal_code' => $buyer['postal_code'] ?? null,
                'city' => $buyer['city'] ?? null,
                'country' => $buyer['country'] ?? null,
                'vat_id' => $buyer['vat_id'] ?? null,
            ],
            'lines' => $this->lines->map(fn (InvoiceLine $line) => [
                'description' => $line->description,
                'quantity' => (float) $line->quantity,
                'unit' => $line->unit,
                'unit_price' => (float) $line->unit_price,
                'vat_rate' => (float) $line->vat_rate,
                'net' => (float) $line->net(),
            ])->values(),
            'net' => (float) $totals['net'],
            'vat' => (float) $totals['vat'],
            'gross' => (float) $totals['gross'],
            'vat_rates' => collect($totals['vat_rates'])->map(fn (array $rate) => [
                'rate' => (float) $rate['rate'],
                'net' => (float) $rate['net'],
                'vat' => (float) $rate['vat'],
            ])->values(),
        ];
    }
}
