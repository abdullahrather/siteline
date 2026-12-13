<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // What the team did on site, in their words, for the job report. Written on devices,
        // offline too, so the time of the last change decides which one wins.
        Schema::table('work_orders', function (Blueprint $table) {
            $table->text('work_notes')->nullable();
            $table->timestamp('work_notes_changed_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('work_orders', function (Blueprint $table) {
            $table->dropColumn(['work_notes', 'work_notes_changed_at']);
        });
    }
};
