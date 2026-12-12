<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('invoices', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('company_id')->constrained()->cascadeOnDelete();
            // Invoices stay with their customer and job: neither can be deleted while it has one.
            $table->foreignUuid('customer_id')->constrained()->restrictOnDelete();
            $table->foreignUuid('work_order_id')->nullable()->unique()->constrained()->restrictOnDelete();
            $table->string('status', 20);
            // Given when the invoice is issued: per company and year, without gaps.
            $table->string('number', 20)->nullable();
            $table->string('title');
            $table->char('currency', 3);
            $table->date('issued_on')->nullable();
            $table->date('due_on')->nullable();
            $table->date('paid_on')->nullable();
            // The seller's and buyer's details as they were when it was issued.
            $table->json('seller')->nullable();
            $table->json('buyer')->nullable();
            $table->timestamps();
            $table->unique(['company_id', 'number']);
            $table->index(['company_id', 'created_at']);
        });

        Schema::create('invoice_lines', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('invoice_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('position');
            $table->string('description');
            $table->decimal('quantity', 12, 3);
            $table->string('unit', 20);
            // Net, in the invoice's currency; negative for a discount.
            $table->decimal('unit_price', 12, 2);
            $table->decimal('vat_rate', 5, 2);
            $table->index(['invoice_id', 'position']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('invoice_lines');
        Schema::dropIfExists('invoices');
    }
};
