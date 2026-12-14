<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\InvoiceResource;
use App\Models\Invoice;
use App\Models\WorkOrder;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Gate;

/**
 * A job's invoice. Asked for the first time, it starts as a draft with a line for the time
 * worked, at the company's hourly rate, and a line for each material, priced at 0 for the office
 * to fill in. Asked again, it's the same invoice. With `partial`, it's a new down payment
 * invoice instead, each time.
 */
class JobInvoiceController extends Controller
{
    public function __invoke(Request $request, WorkOrder $job): JsonResponse
    {
        Gate::authorize('update', $job);
        $request->validate([
            // The language of the line texts; the app sends its own.
            'locale' => ['nullable', 'in:en,de'],
            // A new down payment invoice, instead of the job's final invoice.
            'partial' => ['sometimes', 'boolean'],
        ]);

        if ($request->boolean('partial')) {
            App::setLocale($request->string('locale', config()->string('app.locale'))->toString());

            return (new InvoiceResource(Invoice::startPartialFor($job)->load(InvoiceController::DETAILS)))->response()->setStatusCode(201);
        }

        if ($existing = $job->invoice) {
            return (new InvoiceResource($existing->load(InvoiceController::DETAILS)))->response();
        }

        App::setLocale($request->string('locale', config()->string('app.locale'))->toString());
        try {
            $invoice = Invoice::startFor($job);
        } catch (UniqueConstraintViolationException) {
            // Started by another request just now.
            $invoice = $job->invoice()->sole();

            return (new InvoiceResource($invoice->load(InvoiceController::DETAILS)))->response();
        }

        return (new InvoiceResource($invoice->load(InvoiceController::DETAILS)))->response()->setStatusCode(201);
    }
}
