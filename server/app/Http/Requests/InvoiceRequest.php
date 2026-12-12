<?php

namespace App\Http\Requests;

use App\Enums\Unit;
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
            'lines' => ['required', 'array', 'min:1', 'max:200'],
            'lines.*.description' => ['required', 'string', 'max:255'],
            'lines.*.quantity' => ['required', 'numeric', 'gt:0', 'max:999999', 'decimal:0,3'],
            'lines.*.unit' => ['required', Rule::enum(Unit::class)],
            // Net; negative for a discount.
            'lines.*.unit_price' => ['required', 'numeric', 'min:-9999999.99', 'max:9999999.99', 'decimal:0,2'],
            'lines.*.vat_rate' => ['required', 'numeric', 'min:0', 'max:100', 'decimal:0,2'],
        ];
    }

    /** @return list<array{description: string, quantity: string, unit: string, unit_price: string, vat_rate: string}> */
    public function lines(): array
    {
        /** @var list<array{description: string, quantity: int|float|string, unit: string, unit_price: int|float|string, vat_rate: int|float|string}> $lines */
        $lines = $this->validated('lines');

        return array_map(fn (array $line) => [
            'description' => trim($line['description']),
            'quantity' => (string) $line['quantity'],
            'unit' => $line['unit'],
            'unit_price' => (string) $line['unit_price'],
            'vat_rate' => (string) $line['vat_rate'],
        ], $lines);
    }
}
