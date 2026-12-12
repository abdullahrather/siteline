<?php

namespace App\Http\Resources;

use App\Models\Quote;
use App\Models\QuoteLine;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Quote */
class QuoteResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        $totals = $this->totals();

        return [
            'id' => $this->id,
            'status' => $this->status,
            'number' => $this->number,
            'title' => $this->title,
            'currency' => $this->currency,
            'customer' => ['id' => $this->customer->id, 'name' => $this->customer->name],
            'site' => new SiteResource($this->site),
            // The job made when the customer accepted.
            'job' => $this->workOrder === null ? null : ['id' => $this->workOrder->id, 'title' => $this->workOrder->title],
            'valid_until' => $this->valid_until?->toDateString(),
            'sent_on' => $this->sent_on?->toDateString(),
            'lines' => $this->lines->map(fn (QuoteLine $line) => [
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
