<?php

namespace App\Http\Resources;

use App\Models\ChecklistItem;
use App\Models\JobPhoto;
use App\Models\Material;
use App\Models\TimeEntry;
use App\Models\WorkOrder;
use Carbon\CarbonImmutable;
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
            // What the team did, written on site.
            'work_notes' => $this->work_notes,
            'status' => $this->status,
            'starts_at' => $this->starts_at,
            'ends_at' => $this->ends_at,
            'customer' => ['id' => $this->customer->id, 'name' => $this->customer->name],
            'site' => new SiteResource($this->site),
            'assignees' => $this->assignees->map(fn ($user) => ['id' => $user->id, 'name' => $user->name])->values(),
            'checklist' => $this->checklistItems->map(fn (ChecklistItem $item) => [
                'id' => $item->id,
                'label' => $item->label,
                'done' => $item->done,
            ])->values(),
            'time_entries' => $this->timeEntries->map(fn (TimeEntry $entry) => [
                'id' => $entry->id,
                'user' => ['id' => $entry->user->id, 'name' => $entry->user->name],
                'started_at' => $entry->started_at,
                'ended_at' => $entry->ended_at,
            ])->values(),
            'materials' => $this->materials->map(fn (Material $material) => [
                'id' => $material->id,
                'user' => ['id' => $material->user->id, 'name' => $material->user->name],
                'description' => $material->description,
                'quantity' => (float) $material->quantity,
                'unit' => $material->unit,
            ])->values(),
            // Fetch the images from GET /api/photos/{id} and GET /api/jobs/{id}/signature.
            'photos' => $this->photos->map(fn (JobPhoto $photo) => [
                'id' => $photo->id,
                'user' => ['id' => $photo->user->id, 'name' => $photo->user->name],
                'taken_at' => $photo->taken_at,
            ])->values(),
            'signature' => $this->signature(),
        ];
    }

    /** @return array{name: string, signed_at: CarbonImmutable}|null */
    private function signature(): ?array
    {
        if ($this->signed_by === null || $this->signed_at === null) {
            return null;
        }

        return ['name' => $this->signed_by, 'signed_at' => $this->signed_at];
    }
}
