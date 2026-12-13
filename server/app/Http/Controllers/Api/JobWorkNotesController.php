<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\WorkOrder;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use LogicException;

/**
 * Saves what the team did on a job, also when it was written offline and sent later. Anyone who
 * can see the job can write it.
 *
 * The later change wins: text written before the last saved change is ignored. Device clocks
 * can run ahead, so a time in the future counts as now.
 */
class JobWorkNotesController extends Controller
{
    public function __invoke(Request $request, WorkOrder $job): JsonResponse
    {
        $request->validate([
            'work_notes' => ['present', 'nullable', 'string', 'max:10000'],
            'changed_at' => ['required', 'date'],
        ]);
        Gate::authorize('view', $job);

        $changedAt = CarbonImmutable::instance($request->date('changed_at') ?? throw new LogicException('Validated above.'))
            ->min(CarbonImmutable::now());
        $applied = $job->work_notes_changed_at === null || $changedAt->greaterThan($job->work_notes_changed_at);
        if ($applied) {
            $notes = trim((string) $request->string('work_notes'));
            $job->work_notes = $notes === '' ? null : $notes;
            $job->work_notes_changed_at = $changedAt;
            $job->save();
        }

        return response()->json([
            'applied' => $applied,
            'data' => new WorkOrderResource($job->load(WorkOrder::DETAILS)),
        ]);
    }
}
