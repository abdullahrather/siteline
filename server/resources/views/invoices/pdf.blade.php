<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <title>{{ $invoice->number ? __('invoices.title').' '.$invoice->number : __('invoices.draft') }}</title>
    <style>
        @page { margin: 18mm 18mm 30mm; }
        body { font-family: 'DejaVu Sans', sans-serif; font-size: 9.5pt; color: #222; }
        .draft { border: 1px solid #b00; color: #b00; text-align: center; padding: 4px; margin-bottom: 12px; font-weight: bold; }
        .seller { font-size: 13pt; font-weight: bold; }
        .sender { font-size: 7.5pt; color: #555; border-bottom: 1px solid #999; display: inline-block; margin-top: 18mm; }
        .addresses { width: 100%; }
        .addresses td { vertical-align: top; }
        .facts td { padding: 1px 0 1px 10px; }
        .facts td:first-child { color: #555; }
        h1 { font-size: 15pt; margin: 14mm 0 4mm; }
        table.lines { width: 100%; border-collapse: collapse; }
        .lines th { font-size: 8pt; color: #555; font-weight: normal; text-align: left; border-bottom: 1px solid #999; padding: 3px 4px; }
        .lines td { padding: 4px; vertical-align: top; border-bottom: 1px solid #e3e3e3; }
        .num { text-align: right; white-space: nowrap; }
        .lines th.num { text-align: right; }
        table.totals { margin-left: auto; margin-top: 6px; border-collapse: collapse; }
        .totals td { padding: 2px 4px 2px 24px; }
        .totals .gross td { border-top: 1px solid #222; font-weight: bold; padding-top: 4px; }
        .pay { margin-top: 10mm; }
        footer { position: fixed; bottom: -22mm; left: 0; right: 0; font-size: 7.5pt; color: #555; border-top: 1px solid #ccc; padding-top: 4px; }
        footer td { vertical-align: top; padding-right: 14px; }
    </style>
</head>
<body>
<footer>
    <table>
        <tr>
            <td>
                {{ $seller['name'] }}<br>
                @if ($seller['street']){{ $seller['street'] }}<br>{{ $seller['postal_code'] }} {{ $seller['city'] }}@endif
            </td>
            <td>
                @if ($seller['email']){{ $seller['email'] }}<br>@endif
                @if ($seller['phone']){{ $seller['phone'] }}@endif
            </td>
            <td>
                @if ($seller['vat_id']){{ __('invoices.vat_id') }} {{ $seller['vat_id'] }}<br>@endif
                @if ($seller['tax_number']){{ __('invoices.tax_number') }} {{ $seller['tax_number'] }}@endif
            </td>
            <td>
                @if ($seller['iban'])IBAN {{ $seller['iban'] }}<br>@endif
                @if ($seller['bic'])BIC {{ $seller['bic'] }}@endif
            </td>
        </tr>
    </table>
</footer>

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
                    <tr><td>{{ __('invoices.due_on') }}</td><td>{{ $date($invoice->due_on) }}</td></tr>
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

<h1>{{ __('invoices.title') }} {{ $invoice->number }}</h1>
<p>{{ $invoice->title }}</p>

<table class="lines">
    <tr>
        <th>{{ __('invoices.position') }}</th>
        <th>{{ __('invoices.description') }}</th>
        <th class="num">{{ __('invoices.quantity') }}</th>
        <th class="num">{{ __('invoices.unit_price') }}</th>
        <th class="num">{{ __('invoices.vat') }}</th>
        <th class="num">{{ __('invoices.amount') }}</th>
    </tr>
    @foreach ($invoice->lines as $line)
        <tr>
            <td>{{ $loop->iteration }}</td>
            <td>{{ $line->description }}</td>
            <td class="num">{{ $number($line->quantity, 3) }} {{ __('invoices.units.'.$line->unit->value) }}</td>
            <td class="num">{{ $money($line->unit_price) }}</td>
            <td class="num">{{ $number($line->vat_rate, 2) }} %</td>
            <td class="num">{{ $money($line->net()) }}</td>
        </tr>
    @endforeach
</table>

<table class="totals">
    <tr><td>{{ __('invoices.net_total') }}</td><td class="num">{{ $money($totals['net']) }}</td></tr>
    @foreach ($totals['vat_rates'] as $rate)
        <tr><td>{{ __('invoices.vat_at', ['rate' => $number($rate['rate'], 2)]) }}</td><td class="num">{{ $money($rate['vat']) }}</td></tr>
    @endforeach
    <tr class="gross"><td>{{ __('invoices.gross_total') }}</td><td class="num">{{ $money($totals['gross']) }}</td></tr>
</table>

@if ($invoice->number && ! $invoice->paid_on && $seller['iban'])
    <p class="pay">{{ __('invoices.pay_by', ['amount' => $money($totals['gross']), 'date' => $date($invoice->due_on), 'number' => $invoice->number]) }}</p>
@endif
</body>
</html>
