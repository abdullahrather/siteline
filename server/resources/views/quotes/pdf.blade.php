<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <title>{{ $quote->number ? __('quotes.title').' '.$quote->number : __('quotes.draft') }}</title>
    @include('documents.style')
</head>
<body>
@include('documents.footer', ['seller' => $seller])

@if ($quote->number === null)
    <div class="draft">{{ __('quotes.draft_notice') }}</div>
@endif

<div class="seller">{{ $seller['name'] }}</div>

<table class="addresses">
    <tr>
        <td>
            <div class="sender">{{ collect([$seller['name'], $seller['street'], trim(($seller['postal_code'] ?? '').' '.($seller['city'] ?? ''))])->filter()->join(' · ') }}</div><br>
            {{ $quote->customer->name }}<br>
            @if ($quote->customer->street){{ $quote->customer->street }}<br>{{ $quote->customer->postal_code }} {{ $quote->customer->city }}@endif
        </td>
        <td style="text-align: right;">
            <table class="facts" style="margin-left: auto; margin-top: 18mm;">
                @if ($quote->number)
                    <tr><td>{{ __('quotes.number') }}</td><td>{{ $quote->number }}</td></tr>
                    <tr><td>{{ __('quotes.date') }}</td><td>{{ $date($quote->sent_on) }}</td></tr>
                @endif
                @if ($quote->valid_until)
                    <tr><td>{{ __('quotes.valid_until') }}</td><td>{{ $date($quote->valid_until) }}</td></tr>
                @endif
                <tr><td>{{ __('quotes.site') }}</td><td>{{ collect([$quote->site->name, $quote->site->street, $quote->site->city])->filter()->join(', ') }}</td></tr>
            </table>
        </td>
    </tr>
</table>

<h1>{{ __('quotes.title') }} {{ $quote->number }}</h1>
<p>{{ $quote->title }}</p>

@include('documents.lines', ['document' => $quote, 'grossLabel' => __('quotes.gross_total')])

@if ($quote->valid_until)
    <p class="pay">{{ __('quotes.valid_note', ['date' => $date($quote->valid_until)]) }}</p>
@endif
</body>
</html>
