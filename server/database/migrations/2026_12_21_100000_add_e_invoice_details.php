<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Where Peppol delivers e-invoices: a scheme and an identifier, such as 9930:DE123456789.
        Schema::table('companies', function (Blueprint $table) {
            $table->string('peppol_id', 100)->nullable();
        });

        // What e-invoices to a business or public body carry about the customer.
        Schema::table('customers', function (Blueprint $table) {
            $table->string('vat_id', 20)->nullable();
            // The customer's own reference for routing the invoice, such as a Leitweg-ID.
            $table->string('buyer_reference', 100)->nullable();
            $table->string('peppol_id', 100)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('customers', function (Blueprint $table) {
            $table->dropColumn(['vat_id', 'buyer_reference', 'peppol_id']);
        });
        Schema::table('companies', function (Blueprint $table) {
            $table->dropColumn('peppol_id');
        });
    }
};
