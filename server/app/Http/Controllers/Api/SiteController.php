<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\SiteRequest;
use App\Http\Resources\SiteResource;
use App\Models\Customer;
use App\Models\Quote;
use App\Models\Site;
use App\Services\Geocoder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;

class SiteController extends Controller
{
    public function store(SiteRequest $request, Customer $customer, Geocoder $geocoder): JsonResponse
    {
        Gate::authorize('update', $customer);

        $site = $customer->sites()->make($request->validated());
        $site->company_id = $customer->company_id;
        $geocoder->locate($site);
        $site->save();

        return (new SiteResource($site))->response()->setStatusCode(201);
    }

    public function update(SiteRequest $request, Site $site, Geocoder $geocoder): SiteResource
    {
        Gate::authorize('update', $site);

        $site->fill($request->validated());
        if ($site->addressChanged()) {
            $geocoder->locate($site);
        }
        $site->save();
        $site->workOrders()->touch(); // Their jobs carry the address, so devices fetch them again.

        return new SiteResource($site);
    }

    /** Sites with jobs stay, so the job history keeps its address. */
    public function destroy(Site $site): Response
    {
        Gate::authorize('delete', $site);

        abort_if($site->workOrders()->exists(), 409, 'This site has jobs, so it can\'t be deleted.');
        abort_if(Quote::query()->where('site_id', $site->id)->exists(), 409, 'This site has quotes, so it can\'t be deleted.');

        $site->delete();

        return response()->noContent();
    }
}
