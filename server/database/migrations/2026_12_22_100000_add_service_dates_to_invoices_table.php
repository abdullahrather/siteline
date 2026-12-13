<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // When the work was done, which German invoices have to state: one day, or a period
        // when there's an end date.
        Schema::table('invoices', function (Blueprint $table) {
            $table->date('service_from')->nullable();
            $table->date('service_until')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropColumn(['service_from', 'service_until']);
        });
    }
};
