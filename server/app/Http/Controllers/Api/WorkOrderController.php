<?php

namespace App\Http\Controllers\Api;

use App\Enums\JobStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\WorkOrderRequest;
use App\Http\Resources\WorkOrderResource;
use App\Models\User;
use App\Models\WorkOrder;
use App\Services\JobNotifier;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;

/** Jobs. Workers get only the jobs they're assigned to. */
class WorkOrderController extends Controller
{
    /** Jobs by start time, 100 a page, with optional filters. */
    public function index(Request $request, #[CurrentUser] User $user): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', WorkOrder::class);

        $filters = $request->validate([
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date', 'after_or_equal:from'],
            'status' => ['nullable', Rule::enum(JobStatus::class)],
            'customer_id' => ['nullable', 'uuid'],
            'assignee_id' => ['nullable', 'integer'],
            // Only jobs without a start time, such as those made from accepted quotes.
            'unscheduled' => ['sometimes', 'accepted'],
            'page' => ['nullable', 'integer', 'min:1'],
        ]);

        $jobs = $user->company->workOrders()
            ->with(WorkOrder::DETAILS)
            ->when(! $user->role->managesWork(), fn (Builder $query) => $query->assignedTo($user))
            ->when($filters['from'] ?? null, fn (Builder $query, $from) => $query->where('starts_at', '>=', $from))
            ->when($filters['to'] ?? null, fn (Builder $query, $to) => $query->where('starts_at', '<', $to))
            ->when($filters['unscheduled'] ?? null, fn (Builder $query) => $query->whereNull('starts_at'))
            ->when($filters['status'] ?? null, fn (Builder $query, $status) => $query->where('status', $status))
            ->when($filters['customer_id'] ?? null, fn (Builder $query, $id) => $query->where('customer_id', $id))
            ->when($filters['assignee_id'] ?? null, fn (Builder $query, $id) => $query
                ->whereHas('assignees', fn (Builder $assignees) => $assignees->whereKey($id)))
            ->orderByRaw('starts_at asc nulls last')
            ->orderBy('title')
            ->paginate(100);

        return WorkOrderResource::collection($jobs);
    }

    public function store(WorkOrderRequest $request, #[CurrentUser] User $user, JobNotifier $notifier): JsonResponse
    {
        Gate::authorize('create', WorkOrder::class);

        $job = DB::transaction(function () use ($request, $user) {
            $job = $user->company->workOrders()->make($request->jobFields());
            $job->customer_id = $request->string('customer_id')->value();
            $job->site_id = $request->string('site_id')->value();
            $job->save();
            $job->assignees()->sync($request->array('assignee_ids'));
            if ($request->has('checklist')) {
                $job->replaceChecklist($request->checklist());
            }

            return $job;
        });
        $notifier->assignmentsChanged($job, ['attached' => $request->array('assignee_ids')], $user);

        return (new WorkOrderResource($job->load(WorkOrder::DETAILS)))->response()->setStatusCode(201);
    }

    public function show(WorkOrder $job): WorkOrderResource
    {
        Gate::authorize('view', $job);

        return new WorkOrderResource($job->load(WorkOrder::DETAILS));
    }

    public function update(WorkOrderRequest $request, WorkOrder $job, #[CurrentUser] User $user, JobNotifier $notifier): WorkOrderResource
    {
        Gate::authorize('update', $job);
        // The quote and invoice are the customer's; they can't move to another one with the job.
        abort_if(
            $request->string('customer_id')->value() !== $job->customer_id
                && ($job->invoices()->exists() || $job->quote()->exists()),
            409,
            'This job has a quote or invoice, so its customer can\'t change.',
        );

        [$assignments, $statusChanged] = DB::transaction(function () use ($request, $job) {
            $job->fill($request->jobFields());
            $job->customer_id = $request->string('customer_id')->value();
            $job->site_id = $request->string('site_id')->value();
            $job->save();
            $statusChanged = $job->wasChanged('status');
            $assignments = $job->assignees()->sync($request->array('assignee_ids'));
            if ($request->has('checklist')) {
                $job->replaceChecklist($request->checklist());
            }
            $job->touch(); // A change of assignees alone is a change to sync too.

            return [$assignments, $statusChanged];
        });
        $notifier->assignmentsChanged($job, $assignments, $user);
        if ($statusChanged) {
            $notifier->statusChanged($job, $user);
        }

        return new WorkOrderResource($job->load(WorkOrder::DETAILS));
    }

    /** Jobs with an invoice stay, so the invoice keeps its job. */
    public function destroy(WorkOrder $job): Response
    {
        Gate::authorize('delete', $job);
        abort_if($job->invoices()->exists(), 409, 'This job has an invoice, so it can\'t be deleted.');
        abort_if($job->quote()->exists(), 409, 'This job comes from a quote, so it can\'t be deleted.');

        $job->delete();

        return response()->noContent();
    }
}
