<?php

namespace App\Http\Controllers\Api;

use App\Enums\Unit;
use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\Material;
use App\Models\WorkOrder;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;
use LogicException;

/**
 * Material is recorded on the device, offline too, so the device picks the ID, as with time
 * entries. Sending it again saves it again; deleting one that's gone already is fine.
 * People change only what they recorded themselves.
 */
class MaterialController extends Controller
{
    /** Saves material used on a job: added or corrected. */
    public function update(Request $request, string $material): WorkOrderResource
    {
        $request->validate([
            'job_id' => ['required', 'uuid'],
            'description' => ['required', 'string', 'max:255'],
            'quantity' => ['required', 'numeric', 'gt:0', 'max:999999999', 'decimal:0,3'],
            'unit' => ['required', Rule::enum(Unit::class)->except(Unit::Hour)],
        ]);
        $job = WorkOrder::find($request->string('job_id')->toString());
        abort_if($job === null, 404);
        Gate::authorize('view', $job);

        $user = $request->user() ?? throw new LogicException('Signed in.');
        $used = Material::find($material) ?? new Material;
        if ($used->exists) {
            abort_if($used->user_id !== $user->id, 404);
            abort_if($used->work_order_id !== $job->id, 409, 'This material belongs to another job.');
        } else {
            $used->id = $material;
            $used->user_id = $user->id;
            $used->work_order_id = $job->id;
        }
        $used->description = $request->string('description')->trim()->toString();
        $used->quantity = $request->string('quantity')->toString();
        $used->unit = $request->enum('unit', Unit::class) ?? throw new LogicException('Validated above.');
        $used->save();

        return new WorkOrderResource($job->load(WorkOrder::DETAILS));
    }

    public function destroy(Request $request, string $material): Response
    {
        $used = Material::find($material);
        if ($used !== null) {
            abort_if($used->user_id !== $request->user()?->id, 404);
            $used->delete();
        }

        return response()->noContent();
    }
}
