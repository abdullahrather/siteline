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
                @if ($seller['vat_id']){{ __('documents.vat_id') }} {{ $seller['vat_id'] }}<br>@endif
                @if ($seller['tax_number']){{ __('documents.tax_number') }} {{ $seller['tax_number'] }}@endif
            </td>
            <td>
                @if ($seller['iban'])IBAN {{ $seller['iban'] }}<br>@endif
                @if ($seller['bic'])BIC {{ $seller['bic'] }}@endif
            </td>
        </tr>
    </table>
</footer>
