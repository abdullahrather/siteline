<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <title>{{ __('report.title') }}: {{ $job->title }}</title>
    <style>
        @page { margin: 18mm 16mm 20mm; }
        body { font-family: 'DejaVu Sans', sans-serif; font-size: 10pt; color: #222; }
        header { border-bottom: 1px solid #999; padding-bottom: 6px; margin-bottom: 14px; }
        header .company { font-size: 9pt; color: #555; }
        h1 { font-size: 17pt; margin: 2px 0 0; }
        h2 { font-size: 12pt; margin: 18px 0 6px; border-bottom: 1px solid #ddd; padding-bottom: 3px; }
        table { width: 100%; border-collapse: collapse; }
        td, th { text-align: left; vertical-align: top; padding: 3px 6px 3px 0; }
        th { font-size: 9pt; color: #555; font-weight: normal; }
        .facts td:first-child { width: 28%; color: #555; }
        .num { text-align: right; }
        .total td { border-top: 1px solid #999; font-weight: bold; }
        .tick { width: 16px; }
        .photo { display: inline-block; width: 31%; margin: 0 1.5% 10px 0; vertical-align: top; }
        .photo img { max-width: 100%; max-height: 60mm; }
        .caption { font-size: 8pt; color: #555; }
        .signature img { max-height: 70px; max-width: 260px; }
        footer { position: fixed; bottom: -12mm; left: 0; right: 0; font-size: 8pt; color: #777; }
    </style>
</head>
<body>
<footer>{{ $job->company->name }} · {{ __('report.created', ['when' => $now->isoFormat('LLL')]) }}</footer>

<header>
    <div class="company">{{ $job->company->name }} · {{ __('report.title') }}</div>
    <h1>{{ $job->title }}</h1>
</header>

<table class="facts">
    <tr><td>{{ __('report.customer') }}</td><td>{{ $job->customer->name }}</td></tr>
    <tr>
        <td>{{ __('report.site') }}</td>
        <td>
            @if ($job->site->name){{ $job->site->name }}<br>@endif
            {{ $job->site->street }}, {{ $job->site->postal_code }} {{ $job->site->city }}
        </td>
    </tr>
    <tr>
        <td>{{ __('report.scheduled') }}</td>
        <td>
            @if ($job->starts_at)
                {{ $local($job->starts_at)->isoFormat('LLLL') }}@if ($job->ends_at) – {{ $local($job->ends_at)->isoFormat('LT') }}@endif
            @else
                {{ __('report.not_scheduled') }}
            @endif
        </td>
    </tr>
    <tr><td>{{ __('report.status') }}</td><td>{{ __('report.statuses.'.$job->status->value) }}</td></tr>
    <tr>
        <td>{{ __('report.assignees') }}</td>
        <td>{{ $job->assignees->isEmpty() ? __('report.nobody') : $job->assignees->pluck('name')->join(', ') }}</td>
    </tr>
</table>

@if ($job->description)
    <h2>{{ __('report.description') }}</h2>
    <p>{!! nl2br(e($job->description)) !!}</p>
@endif

@if ($job->work_notes)
    <h2>{{ __('report.work_done') }}</h2>
    <p>{!! nl2br(e($job->work_notes)) !!}</p>
@endif

@if ($job->checklistItems->isNotEmpty())
    <h2>{{ __('report.checklist') }}</h2>
    <table>
        @foreach ($job->checklistItems as $item)
            <tr><td class="tick">{{ $item->done ? '☑' : '☐' }}</td><td>{{ $item->label }}</td></tr>
        @endforeach
    </table>
@endif

@if ($job->timeEntries->isNotEmpty())
    <h2>{{ __('report.time') }}</h2>
    <table>
        <tr>
            <th>{{ __('report.person') }}</th>
            <th>{{ __('report.date') }}</th>
            <th>{{ __('report.from_to') }}</th>
            <th class="num">{{ __('report.duration') }}</th>
        </tr>
        @foreach ($job->timeEntries as $entry)
            <tr>
                <td>{{ $entry->user->name }}</td>
                <td>{{ $local($entry->started_at)->isoFormat('L') }}</td>
                <td>{{ $local($entry->started_at)->isoFormat('LT') }} – {{ $entry->ended_at ? $local($entry->ended_at)->isoFormat('LT') : __('report.running') }}</td>
                <td class="num">{{ $entry->ended_at ? $duration((int) $entry->started_at->diffInMinutes($entry->ended_at)) : '' }}</td>
            </tr>
        @endforeach
        <tr class="total"><td colspan="3">{{ __('report.total') }}</td><td class="num">{{ $duration($totalMinutes) }}</td></tr>
    </table>
@endif

@if ($job->materials->isNotEmpty())
    <h2>{{ __('report.materials') }}</h2>
    <table>
        <tr>
            <th>{{ __('report.material') }}</th>
            <th class="num">{{ __('report.quantity') }}</th>
            <th>{{ __('report.unit') }}</th>
        </tr>
        @foreach ($job->materials as $material)
            <tr>
                <td>{{ $material->description }}</td>
                <td class="num">{{ Number::format((float) $material->quantity, maxPrecision: 3, locale: App::getLocale()) }}</td>
                <td>{{ __('report.units.'.$material->unit->value) }}</td>
            </tr>
        @endforeach
    </table>
@endif

@if ($job->photos->isNotEmpty())
    <h2>{{ __('report.photos') }}</h2>
    @foreach ($job->photos as $photo)
        <div class="photo">
            <img src="{{ $image($photo->path) }}" alt="">
            <div class="caption">{{ $photo->user->name }}, {{ $local($photo->taken_at)->isoFormat('L LT') }}</div>
        </div>
    @endforeach
@endif

<h2>{{ __('report.signature') }}</h2>
<div class="signature">
    @if ($job->signature_path && $job->signed_at)
        <img src="{{ $image($job->signature_path) }}" alt=""><br>
        {{ __('report.signed_by', ['name' => $job->signed_by, 'when' => $local($job->signed_at)->isoFormat('LLL')]) }}
    @else
        {{ __('report.not_signed') }}
    @endif
</div>
</body>
</html>
