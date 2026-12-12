<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('work_orders', function (Blueprint $table) {
            // When the status last changed, on a device or in the office: the later change wins.
            $table->timestampTz('status_changed_at')->nullable();
            // The sync endpoint asks for jobs changed since a moment.
            $table->index(['company_id', 'updated_at']);
        });
    }

    public function down(): void
    {
        Schema::table('work_orders', function (Blueprint $table) {
            $table->dropIndex(['company_id', 'updated_at']);
            $table->dropColumn('status_changed_at');
        });
    }
};
