<?php

namespace App\Http\Requests;

use App\Enums\JobStatus;
use App\Models\User;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class WorkOrderRequest extends FormRequest
{
    /** @return array<string, list<mixed>> */
    public function rules(): array
    {
        $user = $this->user();
        $companyId = $user instanceof User ? $user->company_id : null;

        return [
            'customer_id' => ['required', 'uuid', Rule::exists('customers', 'id')->where('company_id', $companyId)],
            // The site has to belong to the chosen customer.
            'site_id' => ['required', 'uuid', Rule::exists('sites', 'id')
                ->where('company_id', $companyId)
                ->where('customer_id', Str::isUuid($this->input('customer_id')) ? $this->input('customer_id') : null)],
            'title' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:10000'],
            'status' => ['required', Rule::enum(JobStatus::class)],
            'starts_at' => ['nullable', 'date'],
            'ends_at' => ['nullable', 'date', 'after_or_equal:starts_at'],
            'assignee_ids' => ['present', 'array'],
            'assignee_ids.*' => ['integer', 'distinct', Rule::exists('users', 'id')->where('company_id', $companyId)],
            // Left out, the checklist stays as it is (apps from before checklists don't send it).
            'checklist' => ['sometimes', 'array', 'max:100'],
            'checklist.*.id' => ['nullable', 'uuid'],
            'checklist.*.label' => ['required', 'string', 'max:255'],
        ];
    }

    /**
     * The job's own fields, without the customer, site and assignees, which are set separately.
     *
     * @return array<string, mixed>
     */
    public function jobFields(): array
    {
        return [
            'title' => $this->validated('title'),
            'description' => $this->validated('description'),
            'status' => $this->validated('status'),
            // Saving drops the UTC offset, so store the moment itself, in UTC.
            'starts_at' => $this->date('starts_at')?->utc(),
            'ends_at' => $this->date('ends_at')?->utc(),
        ];
    }

    /**
     * The checklist in its new order.
     *
     * @return list<array{id?: string|null, label: string}>
     */
    public function checklist(): array
    {
        /** @var array<int, array{id?: string|null, label: string}> $items */
        $items = $this->validated('checklist', []);
        // Validated data is built rule by rule, so an item with an ID can come before an earlier one without.
        ksort($items);

        return array_values($items);
    }
}
