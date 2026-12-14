<?php

namespace App\Models;

use Database\Factories\CompanyFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A business using Siteline. Everything else belongs to exactly one company.
 *
 * @property string|null $street
 * @property string|null $postal_code
 * @property string|null $city
 * @property string|null $email
 * @property string|null $phone
 * @property string|null $vat_id
 * @property string|null $tax_number
 * @property string|null $iban
 * @property string|null $bic
 * @property string|null $hourly_rate
 * @property string|null $vat_rate
 * @property int|null $payment_days
 * @property bool $small_business
 */
#[Fillable(['name', 'country', 'currency', 'timezone', 'street', 'postal_code', 'city', 'email', 'phone', 'vat_id', 'tax_number', 'iban', 'bic', 'hourly_rate', 'vat_rate', 'payment_days', 'peppol_id', 'small_business'])]
class Company extends Model
{
    /** @use HasFactory<CompanyFactory> */
    use HasFactory, HasUuids;

    protected function casts(): array
    {
        return [
            'hourly_rate' => 'decimal:2',
            'vat_rate' => 'decimal:2',
            'small_business' => 'boolean',
        ];
    }

    /** @return HasMany<User, $this> */
    public function users(): HasMany
    {
        return $this->hasMany(User::class);
    }

    /** @return HasMany<Customer, $this> */
    public function customers(): HasMany
    {
        return $this->hasMany(Customer::class);
    }

    /** @return HasMany<Site, $this> */
    public function sites(): HasMany
    {
        return $this->hasMany(Site::class);
    }

    /** @return HasMany<Quote, $this> */
    public function quotes(): HasMany
    {
        return $this->hasMany(Quote::class);
    }

    /** @return HasMany<Invoice, $this> */
    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class);
    }

    /** @return HasMany<WorkOrder, $this> */
    public function workOrders(): HasMany
    {
        return $this->hasMany(WorkOrder::class);
    }
}
