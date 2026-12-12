<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A device's Firebase Cloud Messaging token, and the language its notifications are written in.
 *
 * @property int $user_id
 * @property int|null $personal_access_token_id
 * @property string $token
 * @property string $platform
 * @property string $locale
 * @property-read User $user
 */
#[Fillable(['token', 'user_id', 'personal_access_token_id', 'platform', 'locale'])]
class PushToken extends Model
{
    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
