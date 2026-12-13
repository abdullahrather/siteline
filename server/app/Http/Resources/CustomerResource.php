<?php

namespace App\Http\Resources;

use App\Models\Customer;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Customer */
class CustomerResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'phone' => $this->phone,
            'notes' => $this->notes,
            'street' => $this->street,
            'postal_code' => $this->postal_code,
            'city' => $this->city,
            'country' => $this->country,
            'vat_id' => $this->vat_id,
            'buyer_reference' => $this->buyer_reference,
            'peppol_id' => $this->peppol_id,
            'sites_count' => $this->whenCounted('sites'),
            'sites' => SiteResource::collection($this->whenLoaded('sites')),
        ];
    }
}
