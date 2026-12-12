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
        ];
    }
}
