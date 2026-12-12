<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Notifications\DatabaseNotification;

/** @mixin DatabaseNotification */
class NotificationResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        /** @var array{kind: string, job_id: string, job_title: string, starts_at: string|null, by: string|null} $data */
        $data = $this->data;

        return [
            'id' => $this->id,
            /** @var 'assigned'|'unassigned'|'cancelled'|'finished' */
            'kind' => $data['kind'],
            /** @var string */
            'job_id' => $data['job_id'],
            /** @var string */
            'job_title' => $data['job_title'],
            /** @var string|null @format date-time */
            'starts_at' => $data['starts_at'],
            /** @var string|null Who made the change, by name. */
            'by' => $data['by'],
            'read_at' => $this->read_at,
            'created_at' => $this->created_at,
        ];
    }
}
