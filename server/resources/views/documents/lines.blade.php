<table class="lines">
    <tr>
        <th>{{ __('documents.position') }}</th>
        <th>{{ __('documents.description') }}</th>
        <th class="num">{{ __('documents.quantity') }}</th>
        <th class="num">{{ __('documents.unit_price') }}</th>
        <th class="num">{{ __('documents.vat') }}</th>
        <th class="num">{{ __('documents.amount') }}</th>
    </tr>
    @foreach ($document->lines as $line)
        <tr>
            <td>{{ $loop->iteration }}</td>
            <td>{{ $line->description }}</td>
            <td class="num">{{ $number($line->quantity, 3) }} {{ __('documents.units.'.$line->unit->value) }}</td>
            <td class="num">{{ $money($line->unit_price) }}</td>
            <td class="num">{{ $number($line->vat_rate, 2) }} %</td>
            <td class="num">{{ $money($line->net()) }}</td>
        </tr>
    @endforeach
</table>

<table class="totals">
    <tr><td>{{ __('documents.net_total') }}</td><td class="num">{{ $money($totals['net']) }}</td></tr>
    @foreach ($totals['vat_rates'] as $rate)
        <tr><td>{{ __('documents.vat_at', ['rate' => $number($rate['rate'], 2)]) }}</td><td class="num">{{ $money($rate['vat']) }}</td></tr>
    @endforeach
    <tr class="gross"><td>{{ $grossLabel }}</td><td class="num">{{ $money($totals['gross']) }}</td></tr>
</table>
