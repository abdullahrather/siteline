<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // What an invoice needs about the seller. Empty until the owner fills it in.
        Schema::table('companies', function (Blueprint $table) {
            $table->string('street')->nullable();
            $table->string('postal_code', 20)->nullable();
            $table->string('city')->nullable();
            $table->string('email')->nullable();
            $table->string('phone', 50)->nullable();
            $table->string('vat_id', 20)->nullable();
            $table->string('tax_number', 30)->nullable();
            $table->string('iban', 34)->nullable();
            $table->string('bic', 11)->nullable();
            // Net, in the company's currency.
            $table->decimal('hourly_rate', 10, 2)->nullable();
            $table->decimal('vat_rate', 5, 2)->nullable();
            $table->unsignedSmallInteger('payment_days')->nullable();
        });

        // Where invoices go, which may differ from the sites where the work happens.
        Schema::table('customers', function (Blueprint $table) {
            $table->string('street')->nullable();
            $table->string('postal_code', 20)->nullable();
            $table->string('city')->nullable();
            $table->char('country', 2)->nullable();
        });

        // Material used on a job, recorded on site. The id comes from the device, like time entries.
        Schema::create('materials', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('work_order_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('description');
            $table->decimal('quantity', 12, 3);
            $table->string('unit', 20);
            $table->timestamps();
            $table->index(['work_order_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('materials');
        Schema::table('customers', function (Blueprint $table) {
            $table->dropColumn(['street', 'postal_code', 'city', 'country']);
        });
        Schema::table('companies', function (Blueprint $table) {
            $table->dropColumn(['street', 'postal_code', 'city', 'email', 'phone', 'vat_id', 'tax_number', 'iban', 'bic', 'hourly_rate', 'vat_rate', 'payment_days']);
        });
    }
};
