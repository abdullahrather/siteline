<?php

namespace App\Http\Requests;

use App\Enums\Unit;
use App\Enums\VatTreatment;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/** A draft invoice's title, currency and lines. */
class InvoiceRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'title' => ['required', 'string', 'max:255'],
            // ISO 4217, such as EUR or GBP.
            'currency' => ['required', 'string', 'regex:/^[A-Z]{3}$/'],
            // When the work was done: a day, or a period with an end date.
            'service_from' => ['nullable', 'required_with:service_until', 'date_format:Y-m-d'],
            'service_until' => ['nullable', 'date_format:Y-m-d', 'after:service_from'],
            // Without it, the invoice keeps what it has.
            'vat_treatment' => ['sometimes', Rule::enum(VatTreatment::class)],
            'lines' => ['required', 'array', 'min:1', 'max:200'],
            'lines.*.description' => ['required', 'string', 'max:255'],
            'lines.*.quantity' => ['required', 'numeric', 'gt:0', 'max:999999', 'decimal:0,3'],
            'lines.*.unit' => ['required', Rule::enum(Unit::class)],
            // Net; negative for a discount.
            'lines.*.unit_price' => ['required', 'numeric', 'min:-9999999.99', 'max:9999999.99', 'decimal:0,2'],
            'lines.*.vat_rate' => ['required', 'numeric', 'min:0', 'max:100', 'decimal:0,2'],
        ];
    }

    /**
     * The lines; with reverse charge or as a small business, every rate is 0, whatever was sent.
     *
     * @return list<array{description: string, quantity: string, unit: string, unit_price: string, vat_rate: string}>
     */
    public function lines(VatTreatment $treatment = VatTreatment::Standard): array
    {
        /** @var list<array{description: string, quantity: int|float|string, unit: string, unit_price: int|float|string, vat_rate: int|float|string}> $lines */
        $lines = $this->validated('lines');

        return array_map(fn (array $line) => [
            'description' => trim($line['description']),
            'quantity' => (string) $line['quantity'],
            'unit' => $line['unit'],
            'unit_price' => (string) $line['unit_price'],
            'vat_rate' => $treatment === VatTreatment::Standard ? (string) $line['vat_rate'] : '0',
        ], $lines);
    }
}
