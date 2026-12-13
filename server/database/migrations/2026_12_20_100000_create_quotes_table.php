<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('quotes', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('company_id')->constrained()->cascadeOnDelete();
            // Quotes stay with their customer and site: neither can be deleted while it has one.
            $table->foreignUuid('customer_id')->constrained()->restrictOnDelete();
            $table->foreignUuid('site_id')->constrained()->restrictOnDelete();
            // The job made when the customer accepted.
            $table->foreignUuid('work_order_id')->nullable()->unique()->constrained()->restrictOnDelete();
            $table->string('status', 20);
            // Given when the quote is sent: per company and year, its own series.
            $table->string('number', 20)->nullable();
            $table->string('title');
            $table->char('currency', 3);
            $table->date('valid_until')->nullable();
            $table->date('sent_on')->nullable();
            $table->timestamps();
            $table->unique(['company_id', 'number']);
            $table->index(['company_id', 'created_at']);
        });

        Schema::create('quote_lines', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('quote_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('position');
            $table->string('description');
            $table->decimal('quantity', 12, 3);
            $table->string('unit', 20);
            // Net, in the quote's currency; negative for a discount.
            $table->decimal('unit_price', 12, 2);
            $table->decimal('vat_rate', 5, 2);
            $table->index(['quote_id', 'position']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('quote_lines');
        Schema::dropIfExists('quotes');
    }
};
