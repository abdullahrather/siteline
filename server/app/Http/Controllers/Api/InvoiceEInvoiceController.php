<?php

namespace App\Http\Controllers\Api;

use App\Enums\InvoiceStatus;
use App\Http\Controllers\Controller;
use App\Models\Invoice;
use App\Services\EInvoices\CiiInvoice;
use App\Services\EInvoices\EInvoiceData;
use App\Services\EInvoices\PeppolInvoice;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

/**
 * An issued invoice as an e-invoice: XRechnung (CII) for Germany, or Peppol BIS Billing (UBL)
 * for Peppol and the rest of Europe.
 */
class InvoiceEInvoiceController extends Controller
{
    public function __invoke(Request $request, Invoice $invoice): Response
    {
        Gate::authorize('view', $invoice);
        $request->validate([
            'format' => ['required', 'in:xrechnung,peppol'],
        ]);
        abort_if($invoice->status === InvoiceStatus::Draft, 409, 'Only an issued invoice can be an e-invoice.');
        $invoice->load(['company', 'customer', 'lines']);
        $peppol = $request->input('format') === 'peppol';
        if (($missing = EInvoiceData::missing($invoice, $peppol)) !== []) {
            throw ValidationException::withMessages($missing);
        }

        $data = EInvoiceData::from($invoice);
        $name = str($invoice->number)->slug().($peppol ? '-peppol' : '-xrechnung').'.xml';

        return response($peppol ? PeppolInvoice::render($data) : CiiInvoice::xrechnung($data), 200, [
            'Content-Type' => 'application/xml',
            'Content-Disposition' => 'attachment; filename="'.$name.'"',
        ]);
    }
}
