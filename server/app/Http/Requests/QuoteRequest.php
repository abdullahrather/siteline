<?php

namespace App\Http\Requests;

use App\Models\User;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

/** A draft quote: for whom and where, how long it holds, and its lines like an invoice's. */
class QuoteRequest extends InvoiceRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        // Quotes have no service date or VAT treatment; those come with the invoice.
        $lines = parent::rules();
        unset($lines['service_from'], $lines['service_until'], $lines['vat_treatment']);
        $user = $this->user();
        $companyId = $user instanceof User ? $user->company_id : null;

        return [
            'customer_id' => ['required', 'uuid', Rule::exists('customers', 'id')->where('company_id', $companyId)],
            // The site has to belong to the chosen customer.
            'site_id' => ['required', 'uuid', Rule::exists('sites', 'id')
                ->where('company_id', $companyId)
                ->where('customer_id', Str::isUuid($this->input('customer_id')) ? $this->input('customer_id') : null)],
            'valid_until' => ['nullable', 'date_format:Y-m-d'],
            ...$lines,
        ];
    }
}
