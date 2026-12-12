<?php

namespace App\Http\Resources;

use App\Models\WorkOrder;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin WorkOrder */
class WorkOrderResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'description' => $this->description,
            'status' => $this->status,
            'starts_at' => $this->starts_at,
            'ends_at' => $this->ends_at,
            'customer' => ['id' => $this->customer->id, 'name' => $this->customer->name],
            'site' => new SiteResource($this->site),
            'assignees' => $this->assignees->map(fn ($user) => ['id' => $user->id, 'name' => $user->name])->values(),
        ];
    }
}
