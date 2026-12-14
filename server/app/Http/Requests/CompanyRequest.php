<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

/** The company's own details, as they appear on quotes and invoices. */
class CompanyRequest extends FormRequest
{
    /** @return array<string, list<string>> */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'street' => ['nullable', 'string', 'max:255'],
            'postal_code' => ['nullable', 'string', 'max:20'],
            'city' => ['nullable', 'string', 'max:255'],
            // ISO 3166-1 alpha-2, such as DE or GB.
            'country' => ['required', 'string', 'regex:/^[A-Z]{2}$/'],
            // ISO 4217, such as EUR or GBP.
            'currency' => ['required', 'string', 'regex:/^[A-Z]{3}$/'],
            'email' => ['nullable', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:50'],
            // VAT identification number with its country prefix, such as DE123456789.
            'vat_id' => ['nullable', 'string', 'regex:/^[A-Z]{2}[0-9A-Z+*.]{2,12}$/'],
            'tax_number' => ['nullable', 'string', 'max:30'],
            // Peppol participant ID: an EAS scheme code and the identifier, such as 9930:DE123456789.
            'peppol_id' => ['nullable', 'string', 'max:100', 'regex:/^[0-9]{4}:\S+$/'],
            'iban' => ['nullable', 'string', 'regex:/^[A-Z]{2}[0-9]{2}[0-9A-Z]{11,30}$/'],
            'bic' => ['nullable', 'string', 'regex:/^[A-Z]{6}[0-9A-Z]{2}([0-9A-Z]{3})?$/'],
            'hourly_rate' => ['nullable', 'numeric', 'min:0', 'max:99999999', 'decimal:0,2'],
            'vat_rate' => ['nullable', 'numeric', 'min:0', 'max:100', 'decimal:0,2'],
            'payment_days' => ['nullable', 'integer', 'min:0', 'max:365'],
            // Charges no VAT under § 19 UStG.
            'small_business' => ['sometimes', 'boolean'],
        ];
    }

    /** IBANs and VAT IDs are often typed with spaces and in lower case. */
    protected function prepareForValidation(): void
    {
        foreach (['vat_id', 'iban', 'bic'] as $field) {
            if (is_string($value = $this->input($field))) {
                $this->merge([$field => strtoupper((string) preg_replace('/\s+/', '', $value))]);
            }
        }
    }
}
