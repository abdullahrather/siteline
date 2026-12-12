<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\User;
use App\Models\WorkOrder;
use Carbon\CarbonImmutable;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * What a device keeps offline: the user's jobs from a week ago to a month ahead.
 *
 * `jobs` holds the jobs changed since `since` (all of them without it), and `job_ids` every job
 * the device should keep, so it can drop the rest: deleted, reassigned or out of the window.
 * Pass the returned `cursor` as `since` next time.
 */
class SyncController extends Controller
{
    /** Overlap between syncs, so a change saved while the last sync ran isn't missed. */
    private const OVERLAP_SECONDS = 5;

    public function __invoke(Request $request, #[CurrentUser] User $user): JsonResponse
    {
        $request->validate(['since' => ['nullable', 'date']]);
        $cursor = CarbonImmutable::now();

        $jobs = $user->company->workOrders()
            ->inOfflineWindow()
            ->when(! $user->role->managesWork(), fn (Builder $query) => $query->assignedTo($user));

        $since = $request->date('since');
        $changed = (clone $jobs)
            ->when($since, fn (Builder $query, $since) => $query
                ->where('updated_at', '>=', $since->subSeconds(self::OVERLAP_SECONDS)))
            ->with(WorkOrder::DETAILS)
            ->get();

        return response()->json([
            'cursor' => $cursor->toIso8601ZuluString('microsecond'),
            'jobs' => WorkOrderResource::collection($changed),
            /** @var list<string> */
            'job_ids' => $jobs->pluck('id'),
        ]);
    }
}
