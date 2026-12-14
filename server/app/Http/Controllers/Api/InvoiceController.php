<?php

namespace App\Http\Controllers\Api;

use App\Enums\InvoiceStatus;
use App\Enums\VatTreatment;
use App\Http\Controllers\Controller;
use App\Http\Requests\InvoiceRequest;
use App\Http\Resources\InvoiceResource;
use App\Models\Invoice;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/**
 * Drafts change freely; issuing gives the number and fixes everything on the invoice. After
 * that only the payment changes.
 */
class InvoiceController extends Controller
{
    /** The relations the invoice resource shows. */
    public const DETAILS = ['company', 'customer', 'workOrder', 'lines', 'credits', 'creditNote', 'downPayments.lines'];

    /** Newest first, 50 a page. `status` shows only drafts, issued (unpaid) or paid ones. */
    public function index(Request $request, #[CurrentUser] User $user): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', Invoice::class);
        $request->validate([
            'status' => ['nullable', Rule::enum(InvoiceStatus::class)],
            'page' => ['nullable', 'integer', 'min:1'],
        ]);

        $invoices = $user->company->invoices()
            ->when($request->enum('status', InvoiceStatus::class), fn ($query, $status) => $query->where('status', $status))
            ->with(self::DETAILS)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate(50);

        return InvoiceResource::collection($invoices);
    }

    public function show(Invoice $invoice): InvoiceResource
    {
        Gate::authorize('view', $invoice);

        return new InvoiceResource($invoice->load(self::DETAILS));
    }

    /** Changes a draft: its title, currency and lines. */
    public function update(InvoiceRequest $request, Invoice $invoice): InvoiceResource
    {
        Gate::authorize('update', $invoice);
        $this->ensureDraft($invoice);

        DB::transaction(function () use ($request, $invoice) {
            $this->ensureStillDraft($invoice);
            $invoice->update([
                'title' => $request->string('title')->trim()->toString(),
                'currency' => $request->string('currency')->toString(),
                'service_from' => $request->input('service_from'),
                'service_until' => $request->input('service_until'),
                'vat_treatment' => $request->enum('vat_treatment', VatTreatment::class) ?? $invoice->vat_treatment,
            ]);
            $invoice->lines()->delete();
            foreach ($request->lines($invoice->vat_treatment) as $position => $line) {
                $invoice->lines()->create([...$line, 'position' => $position]);
            }
        });

        return new InvoiceResource($invoice->load(self::DETAILS));
    }

    /** Only drafts can go; an issued invoice keeps its number for good. */
    public function destroy(Invoice $invoice): Response
    {
        Gate::authorize('delete', $invoice);
        $this->ensureDraft($invoice);

        DB::transaction(function () use ($invoice) {
            $this->ensureStillDraft($invoice);
            $invoice->delete();
        });

        return response()->noContent();
    }

    /**
     * Issues a draft: gives it the next number, today's date and the due date from the company's
     * payment term. Needs the company's address and VAT ID or tax number, the customer's billing
     * address and at least one line; what's missing comes back as `company`, `customer` or `lines`.
     */
    public function issue(Invoice $invoice): InvoiceResource
    {
        Gate::authorize('update', $invoice);
        $this->ensureDraft($invoice);
        $invoice->load(self::DETAILS);

        if ($missing = $invoice->missingForIssue()) {
            throw ValidationException::withMessages($missing);
        }
        abort_unless(
            $invoice->issue(CarbonImmutable::now($invoice->company->timezone)->startOfDay()),
            409,
            'This invoice is issued, so it can\'t be changed.',
        );

        return new InvoiceResource($invoice);
    }

    /**
     * Cancels an issued or paid invoice with a credit note (Stornorechnung), which is returned:
     * the next number, today's date, the same lines, and the cancelled invoice's number. The job
     * can then have a new invoice.
     */
    public function cancel(Invoice $invoice): JsonResponse
    {
        Gate::authorize('update', $invoice);
        $invoice->load(self::DETAILS);

        $credit = $invoice->cancel(CarbonImmutable::now($invoice->company->timezone)->startOfDay());
        abort_if($credit === null, 409, 'Only an issued or paid invoice can be cancelled, and only once.');

        return (new InvoiceResource($credit->load(self::DETAILS)))->response()->setStatusCode(201);
    }

    /** Records the day the invoice was paid, or, with `paid_on` empty, that it wasn't after all. */
    public function payment(Request $request, Invoice $invoice): InvoiceResource
    {
        Gate::authorize('update', $invoice);
        abort_if($invoice->status === InvoiceStatus::Draft, 409, 'A draft can\'t be paid yet.');
        abort_if($invoice->status === InvoiceStatus::Cancelled || $invoice->credits_id !== null, 409, 'Cancelled invoices and credit notes aren\'t paid.');
        $request->validate([
            'paid_on' => ['nullable', 'date_format:Y-m-d', 'after_or_equal:'.$invoice->issued_on?->toDateString()],
        ]);

        $paidOn = $request->date('paid_on', 'Y-m-d')?->toImmutable();
        $invoice->paid_on = $paidOn;
        $invoice->status = $paidOn === null ? InvoiceStatus::Issued : InvoiceStatus::Paid;
        $invoice->save();

        return new InvoiceResource($invoice->load(self::DETAILS));
    }

    private function ensureDraft(Invoice $invoice): void
    {
        abort_if($invoice->status !== InvoiceStatus::Draft, 409, 'This invoice is issued, so it can\'t be changed.');
    }

    /** Checks again inside the transaction, with the row locked: it may have been issued meanwhile. */
    private function ensureStillDraft(Invoice $invoice): void
    {
        abort_unless($invoice->lockDraft(), 409, 'This invoice is issued, so it can\'t be changed.');
    }
}
