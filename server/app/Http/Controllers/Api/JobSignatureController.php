<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\WorkOrder;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;
use LogicException;
use RuntimeException;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** The customer's signature on a job, made on a device and uploaded from its queue. */
class JobSignatureController extends Controller
{
    /** Saves the signature, replacing an earlier one. */
    public function store(Request $request, WorkOrder $job): WorkOrderResource
    {
        Gate::authorize('view', $job);
        $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'signed_at' => ['required', 'date'],
            'signature' => ['required', 'image', 'mimes:png', 'max:2048'],
        ]);
        $file = $request->file('signature');
        if (! $file instanceof UploadedFile) {
            throw new LogicException('Validated above.');
        }

        $job->signature_path = $file->storeAs($job->folder(), 'signature.png')
            ?: throw new RuntimeException('Could not store the signature.');
        $job->signed_by = $request->string('name')->trim()->toString();
        $job->signed_at = $request->date('signed_at')?->toImmutable()->utc() ?? throw new LogicException('Validated above.');
        $job->save();

        return new WorkOrderResource($job->load(WorkOrder::DETAILS));
    }

    /**
     * The signature image.
     *
     * @response StreamedResponse
     */
    public function show(WorkOrder $job): StreamedResponse
    {
        Gate::authorize('view', $job);
        abort_if($job->signature_path === null, 404);

        return Storage::response($job->signature_path);
    }
}
