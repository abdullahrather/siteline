<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Quote;
use Barryvdh\DomPDF\Facade\Pdf;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Number;

/** The quote as a PDF, in the language asked for. A draft says so across the top. */
class QuotePdfController extends Controller
{
    public function __invoke(Request $request, Quote $quote): Response
    {
        Gate::authorize('view', $quote);
        $request->validate([
            'locale' => ['nullable', 'in:en,de'],
        ]);
        App::setLocale($request->string('locale', config()->string('app.locale'))->toString());
        $quote->load([...QuoteController::DETAILS, 'company']);
        $locale = App::getLocale();

        $pdf = Pdf::loadView('quotes.pdf', [
            'quote' => $quote,
            'seller' => $quote->company->only(['name', 'street', 'postal_code', 'city', 'email', 'phone', 'vat_id', 'tax_number', 'iban', 'bic']),
            'totals' => $quote->totals(),
            'money' => fn (string $amount) => (string) Number::currency((float) $amount, in: $quote->currency, locale: $locale),
            'number' => fn (string $value, int $decimals) => (string) Number::format((float) $value, maxPrecision: $decimals, locale: $locale),
            'date' => fn (?CarbonImmutable $date) => $date?->settings(['locale' => $locale])->isoFormat('L'),
        ]);

        $name = $quote->number === null ? __('quotes.draft') : __('quotes.title').' '.$quote->number;

        return $pdf->download(str($name)->slug().'.pdf');
    }
}
