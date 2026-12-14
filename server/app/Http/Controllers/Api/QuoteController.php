<?php

namespace App\Http\Controllers\Api;

use App\Enums\QuoteStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\QuoteRequest;
use App\Http\Resources\QuoteResource;
use App\Models\Quote;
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

/**
 * A draft changes freely. Sending gives it its number; then the customer accepts, which makes
 * the job, or declines.
 */
class QuoteController extends Controller
{
    /** The relations the quote resource shows. */
    public const DETAILS = ['customer', 'site', 'workOrder', 'lines'];

    /** Newest first, 50 a page, optionally only those with one `status`. */
    public function index(Request $request, #[CurrentUser] User $user): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', Quote::class);
        $request->validate([
            'status' => ['nullable', Rule::enum(QuoteStatus::class)],
            'page' => ['nullable', 'integer', 'min:1'],
        ]);

        $quotes = $user->company->quotes()
            ->when($request->enum('status', QuoteStatus::class), fn ($query, $status) => $query->where('status', $status))
            ->with(self::DETAILS)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate(50);

        return QuoteResource::collection($quotes);
    }

    public function store(QuoteRequest $request, #[CurrentUser] User $user): JsonResponse
    {
        Gate::authorize('create', Quote::class);

        $quote = DB::transaction(function () use ($request, $user) {
            $quote = $user->company->quotes()->make();
            $quote->status = QuoteStatus::Draft;
            $this->fill($quote, $request);

            return $quote;
        });

        return (new QuoteResource($quote->load(self::DETAILS)))->response()->setStatusCode(201);
    }

    public function show(Quote $quote): QuoteResource
    {
        Gate::authorize('view', $quote);

        return new QuoteResource($quote->load(self::DETAILS));
    }

    /** Changes a draft. */
    public function update(QuoteRequest $request, Quote $quote): QuoteResource
    {
        Gate::authorize('update', $quote);

        DB::transaction(function () use ($request, $quote) {
            $this->ensureStatus($quote, QuoteStatus::Draft);
            $this->fill($quote, $request);
        });

        return new QuoteResource($quote->load(self::DETAILS));
    }

    /** Only drafts can go; a sent quote keeps its number. */
    public function destroy(Quote $quote): Response
    {
        Gate::authorize('delete', $quote);

        DB::transaction(function () use ($quote) {
            $this->ensureStatus($quote, QuoteStatus::Draft);
            $quote->delete();
        });

        return response()->noContent();
    }

    /** Gives a draft the next quote number of the year and today's date, in the company's time zone. */
    public function send(Quote $quote): QuoteResource
    {
        Gate::authorize('update', $quote);
        $quote->load('company');

        abort_unless($quote->send(CarbonImmutable::now($quote->company->timezone)->startOfDay()), 409, 'Only a draft can be sent.');

        return new QuoteResource($quote->load(self::DETAILS));
    }

    /** The customer accepted a sent quote: makes the job, planned and not scheduled yet. */
    public function accept(Quote $quote): QuoteResource
    {
        Gate::authorize('update', $quote);
        $quote->load('company');

        abort_if($quote->accept() === null, 409, 'Only a sent quote can be accepted.');

        return new QuoteResource($quote->load(self::DETAILS));
    }

    /** The customer declined a sent quote. */
    public function decline(Quote $quote): QuoteResource
    {
        Gate::authorize('update', $quote);

        abort_unless($quote->decline(), 409, 'Only a sent quote can be declined.');

        return new QuoteResource($quote->load(self::DETAILS));
    }

    /** The customer changed their mind: a declined quote waits for their answer again. */
    public function reopen(Quote $quote): QuoteResource
    {
        Gate::authorize('update', $quote);

        abort_unless($quote->reopen(), 409, 'Only a declined quote can be reopened.');

        return new QuoteResource($quote->load(self::DETAILS));
    }

    /** Saves the request's fields and lines on [quote]. Call it inside a transaction. */
    private function fill(Quote $quote, QuoteRequest $request): void
    {
        $quote->fill([
            'title' => $request->string('title')->trim()->toString(),
            'currency' => $request->string('currency')->toString(),
            'valid_until' => $request->input('valid_until'),
        ]);
        $quote->customer_id = $request->string('customer_id')->toString();
        $quote->site_id = $request->string('site_id')->toString();
        $quote->save();
        $quote->lines()->delete();
        foreach ($request->lines() as $position => $line) {
            $quote->lines()->create([...$line, 'position' => $position]);
        }
    }

    /** Checks inside the transaction, with the row locked: it may have changed meanwhile. */
    private function ensureStatus(Quote $quote, QuoteStatus $status): void
    {
        abort_unless($quote->lockStatus($status), 409, 'This quote isn\'t a draft any more, so it can\'t be changed.');
    }
}
