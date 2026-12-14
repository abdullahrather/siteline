<?php

namespace App\Http\Resources;

use App\Models\Company;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The company with its billing details, for the office.
 *
 * @mixin Company
 */
class CompanyDetailsResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            ...(new CompanyResource($this->resource))->toArray($request),
            'street' => $this->street,
            'postal_code' => $this->postal_code,
            'city' => $this->city,
            'email' => $this->email,
            'phone' => $this->phone,
            'vat_id' => $this->vat_id,
            'tax_number' => $this->tax_number,
            'peppol_id' => $this->peppol_id,
            'iban' => $this->iban,
            'bic' => $this->bic,
            'hourly_rate' => $this->hourly_rate === null ? null : (float) $this->hourly_rate,
            'vat_rate' => $this->vat_rate === null ? null : (float) $this->vat_rate,
            'payment_days' => $this->payment_days,
            'small_business' => $this->small_business,
        ];
    }
}
