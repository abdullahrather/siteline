<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <title>{{ $name }}</title>
    @include('documents.style')
</head>
<body>
@include('documents.footer', ['seller' => $seller])

@if ($invoice->number === null)
    <div class="draft">{{ __('invoices.draft_notice') }}</div>
@endif

<div class="seller">{{ $seller['name'] }}</div>

<table class="addresses">
    <tr>
        <td>
            <div class="sender">{{ collect([$seller['name'], $seller['street'], trim(($seller['postal_code'] ?? '').' '.($seller['city'] ?? ''))])->filter()->join(' · ') }}</div><br>
            {{ $buyer['name'] }}<br>
            @if ($buyer['street']){{ $buyer['street'] }}<br>{{ $buyer['postal_code'] }} {{ $buyer['city'] }}@if ($buyer['country'] !== $seller['country'])<br>{{ $buyer['country'] }}@endif @endif
        </td>
        <td style="text-align: right;">
            <table class="facts" style="margin-left: auto; margin-top: 18mm;">
                @if ($invoice->number)
                    <tr><td>{{ __('invoices.number') }}</td><td>{{ $invoice->number }}</td></tr>
                    <tr><td>{{ __('invoices.issued_on') }}</td><td>{{ $date($invoice->issued_on) }}</td></tr>
                    @unless ($invoice->credits)
                        <tr><td>{{ __('invoices.due_on') }}</td><td>{{ $date($invoice->due_on) }}</td></tr>
                    @endunless
                @endif
                @if ($invoice->service_until)
                    <tr><td>{{ __('invoices.service_period') }}</td><td>{{ $date($invoice->service_from) }} – {{ $date($invoice->service_until) }}</td></tr>
                @elseif ($invoice->service_from)
                    <tr><td>{{ __('invoices.service_date') }}</td><td>{{ $date($invoice->service_from) }}</td></tr>
                @endif
                @if ($invoice->paid_on)
                    <tr><td>{{ __('invoices.paid_on') }}</td><td>{{ $date($invoice->paid_on) }}</td></tr>
                @endif
                @if ($invoice->workOrder)
                    <tr><td>{{ __('invoices.job') }}</td><td>{{ $invoice->workOrder->title }}</td></tr>
                @endif
            </table>
        </td>
    </tr>
</table>

<h1>{{ $invoice->credits ? $name : __('invoices.title').' '.$invoice->number }}</h1>
<p>{{ $invoice->title }}</p>
@if ($invoice->credits)
    <p>{{ __('invoices.cancels', ['number' => $invoice->credits->number, 'date' => $date($invoice->credits->issued_on)]) }}</p>
@endif

@include('documents.lines', ['document' => $invoice, 'grossLabel' => __($invoice->credits ? 'invoices.credit_total' : 'invoices.gross_total')])

@if ($invoice->vat_treatment === \App\Enums\VatTreatment::ReverseCharge)
    <p>{{ __('invoices.reverse_charge', ['vat_id' => $buyer['vat_id'] ?? '']) }}</p>
@elseif ($invoice->vat_treatment === \App\Enums\VatTreatment::SmallBusiness)
    <p>{{ __('invoices.small_business') }}</p>
@endif

@if ($invoice->number && ! $invoice->credits && ! $invoice->paid_on && $seller['iban'])
    <p class="pay">{{ __('invoices.pay_by', ['amount' => $money($totals['gross']), 'date' => $date($invoice->due_on), 'number' => $invoice->number]) }}</p>
@endif
</body>
</html>
