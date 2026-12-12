<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\WorkOrder;
use Barryvdh\DomPDF\Facade\Pdf;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;

/**
 * The job report: what was done, the checklist, the time, the photos and the customer's
 * signature, as a PDF to hand to the customer.
 */
class JobReportController extends Controller
{
    /**
     * The report as a PDF, with times in the company's time zone.
     *
     * @response Response
     */
    public function __invoke(Request $request, WorkOrder $job): Response
    {
        Gate::authorize('view', $job);
        $request->validate([
            // The report's language; the app sends its own.
            'locale' => ['nullable', 'in:en,de'],
        ]);
        App::setLocale($request->string('locale', config()->string('app.locale'))->toString());
        $job->load(WorkOrder::DETAILS);
        $timezone = $job->company->timezone;
        $local = fn (?CarbonImmutable $time) => $time?->setTimezone($timezone)->locale(App::getLocale());
        $minutes = $job->timeEntries->sum(fn ($entry) => $entry->ended_at === null ? 0 : (int) $entry->started_at->diffInMinutes($entry->ended_at));

        $pdf = Pdf::loadView('reports.job', [
            'job' => $job,
            'local' => $local,
            'duration' => fn (int $minutes) => __('report.hours_minutes', [
                'hours' => intdiv($minutes, 60),
                'minutes' => str_pad((string) ($minutes % 60), 2, '0', STR_PAD_LEFT),
            ]),
            'totalMinutes' => $minutes,
            // Embedded, so the PDF needs nothing from outside.
            'image' => fn (string $path) => 'data:'.Storage::mimeType($path).';base64,'.base64_encode((string) Storage::get($path)),
            'now' => $local(CarbonImmutable::now()),
        ]);

        return $pdf->download(str($job->title)->slug().'.pdf');
    }
}
