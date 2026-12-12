<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\CustomerRequest;
use App\Http\Resources\CustomerResource;
use App\Models\Customer;
use App\Models\Quote;
use App\Models\User;
use Illuminate\Container\Attributes\CurrentUser;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;

class CustomerController extends Controller
{
    /** Customers by name, 50 a page. `q` searches name, email and phone. */
    public function index(Request $request, #[CurrentUser] User $user): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', Customer::class);

        $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'page' => ['nullable', 'integer', 'min:1'],
        ]);

        $search = $request->string('q')->trim()->value();
        $customers = $user->company->customers()
            ->when($search !== '', fn (Builder $query) => $query->where(fn (Builder $match) => $match
                ->whereLike('name', "%{$search}%")
                ->orWhereLike('email', "%{$search}%")
                ->orWhereLike('phone', "%{$search}%")))
            ->withCount('sites')
            ->orderBy('name')
            ->paginate(50);

        return CustomerResource::collection($customers);
    }

    public function store(CustomerRequest $request, #[CurrentUser] User $user): JsonResponse
    {
        Gate::authorize('create', Customer::class);

        $customer = $user->company->customers()->create($request->validated());

        return (new CustomerResource($customer->load('sites')))->response()->setStatusCode(201);
    }

    public function show(Customer $customer): CustomerResource
    {
        Gate::authorize('view', $customer);

        return new CustomerResource($customer->load('sites'));
    }

    public function update(CustomerRequest $request, Customer $customer): CustomerResource
    {
        Gate::authorize('update', $customer);

        $customer->update($request->validated());
        $customer->workOrders()->touch(); // Their jobs carry the name, so devices fetch them again.

        return new CustomerResource($customer->load('sites'));
    }

    /** Customers with jobs stay, so the job history keeps its customer. */
    public function destroy(Customer $customer): Response
    {
        Gate::authorize('delete', $customer);

        abort_if($customer->workOrders()->exists(), 409, 'This customer has jobs, so it can\'t be deleted.');
        abort_if(Quote::query()->where('customer_id', $customer->id)->exists(), 409, 'This customer has quotes, so it can\'t be deleted.');

        $customer->delete();

        return response()->noContent();
    }
}
