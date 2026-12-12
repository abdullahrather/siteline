<?php

namespace App\Http\Requests;

use App\Enums\JobStatus;
use App\Models\User;
use Illuminate\Foundation\Http\FormRequest;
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
                ->where('customer_id', $this->string('customer_id')->value())],
            'title' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:10000'],
            'status' => ['required', Rule::enum(JobStatus::class)],
            'starts_at' => ['nullable', 'date'],
            'ends_at' => ['nullable', 'date', 'after_or_equal:starts_at'],
            'assignee_ids' => ['present', 'array'],
            'assignee_ids.*' => ['integer', 'distinct', Rule::exists('users', 'id')->where('company_id', $companyId)],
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
}
