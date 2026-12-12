<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\ChecklistItem;
use App\Models\WorkOrder;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use LogicException;

/**
 * Ticks a checklist item off or back on, also for changes made offline and sent later.
 *
 * Everyone who sees the job can tick its items. As with the job status, the later change wins
 * and a device time in the future counts as now.
 */
class ChecklistItemController extends Controller
{
    public function __invoke(Request $request, ChecklistItem $item): JsonResponse
    {
        $job = $item->workOrder;
        Gate::authorize('view', $job);
        $request->validate([
            'done' => ['required', 'boolean'],
            'changed_at' => ['required', 'date'],
        ]);

        $changedAt = CarbonImmutable::instance($request->date('changed_at') ?? throw new LogicException('Validated above.'))
            ->min(CarbonImmutable::now());
        $applied = $item->done_changed_at === null || $changedAt->greaterThan($item->done_changed_at);
        if ($applied) {
            $item->done = $request->boolean('done');
            $item->done_by = $request->user()?->id;
            $item->done_changed_at = $changedAt;
            $item->save();
        }

        return response()->json([
            'applied' => $applied,
            'data' => new WorkOrderResource($job->load(WorkOrder::DETAILS)),
        ]);
    }
}
