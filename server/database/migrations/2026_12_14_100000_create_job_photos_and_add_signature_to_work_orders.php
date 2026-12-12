<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('job_photos', function (Blueprint $table) {
            // Made on the device, so an upload sent twice is still one photo.
            $table->uuid('id')->primary();
            $table->foreignUuid('work_order_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('path');
            $table->timestampTz('taken_at');
            $table->timestamps();

            $table->index(['work_order_id', 'taken_at']);
        });

        Schema::table('work_orders', function (Blueprint $table) {
            $table->string('signature_path')->nullable();
            $table->string('signed_by')->nullable();
            $table->timestampTz('signed_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('work_orders', function (Blueprint $table) {
            $table->dropColumn(['signature_path', 'signed_by', 'signed_at']);
        });
        Schema::dropIfExists('job_photos');
    }
};
