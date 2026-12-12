<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\SiteRequest;
use App\Http\Resources\SiteResource;
use App\Models\Customer;
use App\Models\Site;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;

class SiteController extends Controller
{
    public function store(SiteRequest $request, Customer $customer): JsonResponse
    {
        Gate::authorize('update', $customer);

        $site = $customer->sites()->make($request->validated());
        $site->company_id = $customer->company_id;
        $site->save();

        return (new SiteResource($site))->response()->setStatusCode(201);
    }

    public function update(SiteRequest $request, Site $site): SiteResource
    {
        Gate::authorize('update', $site);

        $site->update($request->validated());

        return new SiteResource($site);
    }

    /** Sites with jobs stay, so the job history keeps its address. */
    public function destroy(Site $site): Response|JsonResponse
    {
        Gate::authorize('delete', $site);

        if ($site->workOrders()->exists()) {
            return response()->json(['message' => 'This site has jobs, so it can\'t be deleted.'], 409);
        }
        $site->delete();

        return response()->noContent();
    }
}
