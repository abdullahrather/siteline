<?php

namespace App\Models;

use Database\Factories\SiteFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A place where work happens, such as a customer's house or one of their shops.
 *
 * @property string $street
 * @property string $postal_code
 * @property string $city
 * @property string $country
 * @property float|null $latitude
 * @property float|null $longitude
 */
#[Fillable(['name', 'street', 'postal_code', 'city', 'country', 'notes'])]
class Site extends Model
{
    /** @use HasFactory<SiteFactory> */
    use HasFactory, HasUuids;

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
        ];
    }

    /** Whether the address changed, so the site has to be found on the map again. */
    public function addressChanged(): bool
    {
        return ! $this->exists || $this->isDirty(['street', 'postal_code', 'city', 'country']);
    }

    /** @return BelongsTo<Customer, $this> */
    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    /** @return HasMany<WorkOrder, $this> */
    public function workOrders(): HasMany
    {
        return $this->hasMany(WorkOrder::class);
    }
}
