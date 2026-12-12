<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\TimeEntry;
use App\Models\WorkOrder;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;
use LogicException;

/**
 * Time entries are made on the device, offline too, so the device picks the ID.
 * Sending an entry again saves it again; deleting one that's gone already is fine.
 * People record and change only their own time.
 */
class TimeEntryController extends Controller
{
    /** Saves a time entry: a timer started, stopped or corrected. */
    public function update(Request $request, string $entry): WorkOrderResource
    {
        $request->validate([
            'job_id' => ['required', 'uuid'],
            'started_at' => ['required', 'date'],
            'ended_at' => ['nullable', 'date', 'after_or_equal:started_at'],
        ]);
        $job = WorkOrder::find($request->string('job_id')->toString());
        abort_if($job === null, 404);
        Gate::authorize('view', $job);

        $user = $request->user() ?? throw new LogicException('Signed in.');
        $time = TimeEntry::find($entry) ?? new TimeEntry;
        if ($time->exists) {
            abort_if($time->user_id !== $user->id, 404);
            abort_if($time->work_order_id !== $job->id, 409, 'This time entry belongs to another job.');
        } else {
            $time->id = $entry;
            $time->user_id = $user->id;
            $time->work_order_id = $job->id;
        }
        $time->started_at = $request->date('started_at')?->toImmutable() ?? throw new LogicException('Validated above.');
        $time->ended_at = $request->date('ended_at')?->toImmutable();
        $time->save();

        return new WorkOrderResource($job->load(WorkOrder::DETAILS));
    }

    public function destroy(Request $request, string $entry): Response
    {
        $time = TimeEntry::find($entry);
        if ($time !== null) {
            abort_if($time->user_id !== $request->user()?->id, 404);
            $time->delete();
        }

        return response()->noContent();
    }
}
