<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // An issued invoice is cancelled by a credit note (Stornorechnung): a new document with
        // the next number that names the invoice it cancels. One per invoice.
        Schema::table('invoices', function (Blueprint $table) {
            $table->foreignUuid('credits_id')->nullable()->unique()->constrained('invoices')->restrictOnDelete();
        });
        // A job can be invoiced again once its invoice is cancelled, so it has at most one
        // invoice that isn't.
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropUnique(['work_order_id']);
        });
        DB::statement("create unique index invoices_work_order_id_unique on invoices (work_order_id) where status <> 'cancelled'");
    }

    public function down(): void
    {
        DB::statement('drop index invoices_work_order_id_unique');
        Schema::table('invoices', function (Blueprint $table) {
            $table->unique('work_order_id');
            $table->dropConstrainedForeignId('credits_id');
        });
    }
};
