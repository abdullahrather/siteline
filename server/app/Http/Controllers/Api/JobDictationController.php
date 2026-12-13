<?php

namespace App\Http\Controllers\Api;

use App\Enums\Unit;
use App\Http\Controllers\Controller;
use App\Models\WorkOrder;
use App\Services\Dictation;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use LogicException;
use RuntimeException;

/**
 * Turns a recording of what was done on a job into proposed work notes and materials. Nothing
 * is saved: the app shows the proposal, and the worker saves what they keep as usual.
 *
 * 503 when dictation is off or its servers can't be reached; 422 when nothing could be heard.
 */
class JobDictationController extends Controller
{
    /**
     * @response array{data: array{transcript: string, work_notes: string, materials: list<array{description: string, quantity: float, unit: Unit}>}}
     */
    public function __invoke(Request $request, WorkOrder $job, Dictation $dictation): JsonResponse
    {
        Gate::authorize('view', $job);
        $request->validate([
            // The app sends WAV; nothing else goes on to Whisper's decoder. Up to 25 MB: about
            // 13 minutes at the app's 16 kHz mono.
            'audio' => ['required', 'file', 'mimes:wav', 'max:25600'],
            'language' => ['required', Rule::in(['en', 'de'])],
        ]);
        if (! Dictation::enabled()) {
            return response()->json(['message' => 'Dictation is off on this server.'], 503);
        }
        $audio = $request->file('audio');
        if (! $audio instanceof UploadedFile) {
            throw new LogicException('Validated above.');
        }
        $language = $request->string('language')->value();

        try {
            $transcript = $dictation->transcribe($audio, $language);
            if ($transcript === '') {
                throw ValidationException::withMessages(['audio' => 'Nothing could be heard.']);
            }
            $proposal = $dictation->sort($transcript, $language);
        } catch (RuntimeException $exception) {
            Log::warning('Dictation failed: '.$exception->getMessage(), ['exception' => $exception->getPrevious()]);

            return response()->json(['message' => 'Dictation is not available right now.'], 503);
        }

        return response()->json(['data' => ['transcript' => $transcript, ...$proposal]]);
    }
}
