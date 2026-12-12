<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Invoice;
use Barryvdh\DomPDF\Facade\Pdf;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Number;

/** The invoice as a PDF, in the language asked for. A draft says so across the top. */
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

        $pdf = Pdf::loadView('invoices.pdf', [
            'invoice' => $invoice,
            'seller' => $invoice->seller(),
            'buyer' => $invoice->buyer(),
            'totals' => $invoice->totals(),
            'money' => fn (string $amount) => (string) Number::currency((float) $amount, in: $invoice->currency, locale: $locale),
            'number' => fn (string $value, int $decimals) => (string) Number::format((float) $value, maxPrecision: $decimals, locale: $locale),
            'date' => fn (?CarbonImmutable $date) => $date?->settings(['locale' => $locale])->isoFormat('L'),
        ]);

        $name = $invoice->number === null ? __('invoices.draft') : __('invoices.title').' '.$invoice->number;

        return $pdf->download(str($name)->slug().'.pdf');
    }
}
