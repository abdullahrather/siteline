<?php

namespace App\Policies;

use App\Models\Invoice;
use App\Models\User;
use Illuminate\Auth\Access\Response;

/** Invoices are for owners and the office. */
class InvoicePolicy
{
    use CompanyScoped;

    public function viewAny(User $user): bool
    {
        return $user->role->managesWork();
    }

    public function view(User $user, Invoice $invoice): Response
    {
        return $this->manage($user, $invoice);
    }

    public function update(User $user, Invoice $invoice): Response
    {
        return $this->manage($user, $invoice);
    }

    public function delete(User $user, Invoice $invoice): Response
    {
        return $this->manage($user, $invoice);
    }
}
