<?php

namespace App\Http\Controllers\Api;

use App\Enums\JobStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\User;
use App\Models\WorkOrder;
use App\Services\JobNotifier;
use Carbon\CarbonImmutable;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;
use LogicException;

/**
 * Sets a job's status, also for changes made offline and sent later.
 *
 * The later change wins: a change made before the job's last status change is ignored.
 * Device clocks can run ahead, so a time in the future counts as now.
 */
class JobStatusController extends Controller
{
    public function __invoke(Request $request, WorkOrder $job, #[CurrentUser] User $user, JobNotifier $notifier): JsonResponse
    {
        $request->validate([
            'status' => ['required', Rule::enum(JobStatus::class)],
            'changed_at' => ['required', 'date'],
        ]);
        $status = $request->enum('status', JobStatus::class) ?? throw new LogicException('Validated above.');
        Gate::authorize('updateStatus', [$job, $status]);

        $changedAt = CarbonImmutable::instance($request->date('changed_at') ?? throw new LogicException('Validated above.'))
            ->min(CarbonImmutable::now());
        $applied = $job->status_changed_at === null || $changedAt->greaterThan($job->status_changed_at);
        if ($applied) {
            $job->status = $status;
            $job->status_changed_at = $changedAt;
            $job->save();
            if ($job->wasChanged('status')) {
                $notifier->statusChanged($job, $user);
            }
        }

        return response()->json([
            'applied' => $applied,
            'data' => new WorkOrderResource($job->load(WorkOrder::DETAILS)),
        ]);
    }
}
