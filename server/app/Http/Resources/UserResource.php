<?php

namespace App\Http\Resources;

use App\Models\User;
use App\Services\Dictation;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin User */
class UserResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'role' => $this->role,
            'company' => new CompanyResource($this->whenLoaded('company')),
            // Whether the server can turn spoken words into work notes (see config/services.php).
            'can_dictate' => Dictation::enabled(),
        ];
    }
}
