<?php

namespace App\Http\Controllers\Api;

use App\Enums\InvoiceStatus;
use App\Http\Controllers\Controller;
use App\Models\Invoice;
use App\Services\EInvoices\CiiInvoice;
use App\Services\EInvoices\EInvoiceData;
use Barryvdh\DomPDF\Facade\Pdf;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Number;

/**
 * The invoice as a PDF, in the language asked for. A draft says so across the top; an issued
 * invoice is a ZUGFeRD e-invoice, with its XML inside, when it has what e-invoices need.
 */
class InvoicePdfController extends Controller
{
    public function __invoke(Request $request, Invoice $invoice): Response
    {
        Gate::authorize('view', $invoice);
        $request->validate([
            'locale' => ['nullable', 'in:en,de'],
        ]);
        App::setLocale($request->string('locale', config()->string('app.locale'))->toString());
        $invoice->load(InvoiceController::DETAILS);
        $locale = App::getLocale();
        // A credit note shows its amounts negative: it takes back the invoice it cancels.
        $sign = $invoice->credits === null ? 1 : -1;

        $name = match (true) {
            $invoice->number === null => __('invoices.draft'),
            $invoice->credits !== null => __('invoices.credit_note').' '.$invoice->number,
            $invoice->partial => __('invoices.down_payment').' '.$invoice->number,
            default => __('invoices.title').' '.$invoice->number,
        };
        $pdf = Pdf::loadView('invoices.pdf', [
            'invoice' => $invoice,
            'name' => $name,
            'seller' => $invoice->seller(),
            'buyer' => $invoice->buyer(),
            'totals' => $invoice->totals(),
            'due' => bcsub($invoice->totals()['gross'], $invoice->prepaid(), 2),
            'money' => fn (string $amount) => (string) Number::currency($sign * (float) $amount, in: $invoice->currency, locale: $locale),
            'number' => fn (string $value, int $decimals) => (string) Number::format((float) $value, maxPrecision: $decimals, locale: $locale),
            'date' => fn (?CarbonImmutable $date) => $date?->settings(['locale' => $locale])->isoFormat('L'),
        ]);

        $fileName = str($name)->slug().'.pdf';
        if ($invoice->status === InvoiceStatus::Draft || EInvoiceData::missing($invoice, peppol: false) !== []) {
            return $pdf->download($fileName);
        }

        return response(CiiInvoice::zugferdPdf(EInvoiceData::from($invoice), $pdf->output()), 200, [
            'Content-Type' => 'application/pdf',
            'Content-Disposition' => 'attachment; filename="'.$fileName.'"',
        ]);
    }
}
