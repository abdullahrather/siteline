<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WorkOrderResource;
use App\Models\JobPhoto;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;
use LogicException;
use RuntimeException;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Photos taken on a job. Devices upload them from a queue, offline-made, so the device picks
 * the ID: an upload sent again changes nothing. Everyone who sees the job sees its photos;
 * people delete only their own.
 */
class JobPhotoController extends Controller
{
    /** Uploads a photo. */
    public function store(Request $request, WorkOrder $job, #[CurrentUser] User $user): WorkOrderResource
    {
        Gate::authorize('view', $job);
        $request->validate([
            'id' => ['required', 'uuid'],
            'taken_at' => ['required', 'date'],
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:10240'],
        ]);
        $id = $request->string('id')->toString();

        $photo = JobPhoto::find($id);
        if ($photo !== null) {
            abort_if($photo->work_order_id !== $job->id, 409, 'This photo belongs to another job.');
        } else {
            $file = $request->file('photo');
            if (! $file instanceof UploadedFile) {
                throw new LogicException('Validated above.');
            }
            $photo = new JobPhoto;
            $photo->id = $id;
            $photo->work_order_id = $job->id;
            $photo->user_id = $user->id;
            $photo->taken_at = $request->date('taken_at')?->toImmutable() ?? throw new LogicException('Validated above.');
            $photo->path = $file->storeAs("{$job->folder()}/photos", "{$id}.{$file->extension()}")
                ?: throw new RuntimeException('Could not store the photo.');
            $photo->save();
        }

        return new WorkOrderResource($job->load(WorkOrder::DETAILS));
    }

    /**
     * The photo itself.
     *
     * @response StreamedResponse
     */
    public function show(JobPhoto $photo): StreamedResponse
    {
        Gate::authorize('view', $photo->workOrder);

        return Storage::response($photo->path);
    }

    public function destroy(Request $request, string $photo): Response
    {
        $found = JobPhoto::find($photo);
        if ($found !== null) {
            abort_if($found->user_id !== $request->user()?->id, 404);
            $found->delete();
            Storage::delete($found->path);
        }

        return response()->noContent();
    }
}
