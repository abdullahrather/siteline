<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            // A down payment invoice (Abschlagsrechnung): a job can have any number of them.
            $table->boolean('partial')->default(false);
            // On a final invoice, the down payment invoices it deducts, as they were when it was
            // issued: number, date, net, VAT and total of each.
            $table->jsonb('prepayments')->nullable();
        });
        // A job still has at most one final invoice that isn't cancelled.
        DB::statement('drop index invoices_work_order_id_unique');
        DB::statement("create unique index invoices_work_order_id_unique on invoices (work_order_id) where status <> 'cancelled' and not partial");
    }

    public function down(): void
    {
        DB::statement('drop index invoices_work_order_id_unique');
        DB::statement("create unique index invoices_work_order_id_unique on invoices (work_order_id) where status <> 'cancelled'");
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropColumn(['partial', 'prepayments']);
        });
    }
};
