<?php

namespace App\Models;

use App\Enums\JobStatus;
use App\Enums\QuoteStatus;
use App\Models\Concerns\HasDocumentTotals;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;

/**
 * An offer to a customer for work at one of their sites. Accepted, it becomes a job, and the
 * job's invoice starts from its lines.
 *
 * @property string $company_id
 * @property string $customer_id
 * @property string $site_id
 * @property string|null $work_order_id
 * @property QuoteStatus $status
 * @property string|null $number
 * @property string $title
 * @property string $currency
 * @property CarbonImmutable|null $valid_until
 * @property CarbonImmutable|null $sent_on
 * @property CarbonImmutable $created_at
 * @property-read Company $company
 * @property-read Customer $customer
 * @property-read Site $site
 * @property-read WorkOrder|null $workOrder
 * @property-read Collection<int, QuoteLine> $lines
 */
#[Fillable(['title', 'currency', 'valid_until'])]
class Quote extends Model
{
    use HasDocumentTotals, HasUuids;

    protected function casts(): array
    {
        return [
            'status' => QuoteStatus::class,
            'valid_until' => 'immutable_date',
            'sent_on' => 'immutable_date',
            'created_at' => 'immutable_datetime',
        ];
    }

    /** @return BelongsTo<Company, $this> */
    public function company(): BelongsTo
    {
        return $this->belongsTo(Company::class);
    }

    /** @return BelongsTo<Customer, $this> */
    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    /** @return BelongsTo<Site, $this> */
    public function site(): BelongsTo
    {
        return $this->belongsTo(Site::class);
    }

    /** @return BelongsTo<WorkOrder, $this> */
    public function workOrder(): BelongsTo
    {
        return $this->belongsTo(WorkOrder::class);
    }

    /** @return HasMany<QuoteLine, $this> */
    public function lines(): HasMany
    {
        return $this->hasMany(QuoteLine::class)->orderBy('position');
    }

    /**
     * Locks the quote's row until the transaction ends and says whether it has [status] there,
     * so a request at the same moment can't change it between the check and the change.
     */
    public function lockStatus(QuoteStatus $status): bool
    {
        return self::query()->whereKey($this->id)->lockForUpdate()->first(['id', 'status'])?->status === $status;
    }

    /** Gives a draft the next quote number of the year and dates it. False if it isn't a draft any more. */
    public function send(CarbonImmutable $today): bool
    {
        return DB::transaction(function () use ($today) {
            // One at a time per company, so two quotes never get the same number.
            Company::query()->whereKey($this->company_id)->lockForUpdate()->first();
            if (! $this->lockStatus(QuoteStatus::Draft)) {
                return false;
            }
            $this->number = $this->nextNumber($today->year);
            $this->sent_on = $today;
            $this->status = QuoteStatus::Sent;
            $this->save();

            return true;
        });
    }

    /**
     * The customer said yes: makes the job, planned but not scheduled yet. Null if the quote
     * isn't waiting for an answer any more.
     */
    public function accept(): ?WorkOrder
    {
        return DB::transaction(function () {
            if (! $this->lockStatus(QuoteStatus::Sent)) {
                return null;
            }
            $job = $this->company->workOrders()->make([
                'title' => $this->title,
                'status' => JobStatus::Planned,
            ]);
            $job->customer_id = $this->customer_id;
            $job->site_id = $this->site_id;
            $job->save();

            $this->work_order_id = $job->id;
            $this->status = QuoteStatus::Accepted;
            $this->save();

            return $job;
        });
    }

    /** The customer said no. False if the quote isn't waiting for an answer any more. */
    public function decline(): bool
    {
        return DB::transaction(function () {
            if (! $this->lockStatus(QuoteStatus::Sent)) {
                return false;
            }
            $this->status = QuoteStatus::Declined;
            $this->save();

            return true;
        });
    }

    /** The customer changed their mind after declining: back to waiting for an answer. False if it wasn't declined. */
    public function reopen(): bool
    {
        return DB::transaction(function () {
            if (! $this->lockStatus(QuoteStatus::Declined)) {
                return false;
            }
            $this->status = QuoteStatus::Sent;
            $this->save();

            return true;
        });
    }
}
