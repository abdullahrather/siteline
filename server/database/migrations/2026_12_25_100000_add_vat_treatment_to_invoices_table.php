<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Reverse charge (§ 13b UStG) or small business (§ 19 UStG) invoices carry no VAT.
        Schema::table('invoices', function (Blueprint $table) {
            $table->string('vat_treatment', 20)->default('standard');
        });
        // A small business charges no VAT, so its new invoices start that way.
        Schema::table('companies', function (Blueprint $table) {
            $table->boolean('small_business')->default(false);
        });
    }

    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropColumn('vat_treatment');
        });
        Schema::table('companies', function (Blueprint $table) {
            $table->dropColumn('small_business');
        });
    }
};
