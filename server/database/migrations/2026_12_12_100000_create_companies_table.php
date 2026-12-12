<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('companies', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name');
            $table->char('country', 2);
            $table->char('currency', 3);
            $table->string('timezone');
            $table->timestamps();
        });

        Schema::table('users', function (Blueprint $table) {
            $table->foreignUuid('company_id')->nullable()->constrained()->cascadeOnDelete();
            $table->string('role', 20)->nullable();
        });

        // Users from before companies existed get a company of their own, as its owners.
        if (DB::table('users')->exists()) {
            $companyId = (string) Str::uuid7();
            DB::table('companies')->insert([
                'id' => $companyId,
                'name' => 'My company',
                'country' => 'DE',
                'currency' => 'EUR',
                'timezone' => 'Europe/Berlin',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            DB::table('users')->update(['company_id' => $companyId, 'role' => 'owner']);
        }

        Schema::table('users', function (Blueprint $table) {
            $table->uuid('company_id')->nullable(false)->change();
            $table->string('role', 20)->nullable(false)->change();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropConstrainedForeignId('company_id');
            $table->dropColumn('role');
        });
        Schema::dropIfExists('companies');
    }
};
