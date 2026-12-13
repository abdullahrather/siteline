<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class CustomerRequest extends FormRequest
{
    /** @return array<string, list<string>> */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['nullable', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:50'],
            'notes' => ['nullable', 'string', 'max:5000'],
            // The billing address: all of it or none of it.
            'street' => ['nullable', 'required_with:postal_code,city,country', 'string', 'max:255'],
            'postal_code' => ['nullable', 'required_with:street,city,country', 'string', 'max:20'],
            'city' => ['nullable', 'required_with:street,postal_code,country', 'string', 'max:255'],
            // ISO 3166-1 alpha-2, such as DE or GB.
            'country' => ['nullable', 'required_with:street,postal_code,city', 'string', 'regex:/^[A-Z]{2}$/'],
            // VAT identification number with its country prefix, such as DE123456789.
            'vat_id' => ['nullable', 'string', 'regex:/^[A-Z]{2}[0-9A-Z+*.]{2,12}$/'],
            'buyer_reference' => ['nullable', 'string', 'max:100'],
            // Peppol participant ID: an EAS scheme code and the identifier, such as 9930:DE123456789.
            'peppol_id' => ['nullable', 'string', 'max:100', 'regex:/^[0-9]{4}:\S+$/'],
        ];
    }

    /** VAT IDs are often typed with spaces and in lower case. */
    protected function prepareForValidation(): void
    {
        if (is_string($value = $this->input('vat_id'))) {
            $this->merge(['vat_id' => strtoupper((string) preg_replace('/\s+/', '', $value))]);
        }
    }
}
