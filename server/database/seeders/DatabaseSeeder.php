<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

/** Fictional demo data. Everyone here is made up. */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'owner@example.com'],
            ['name' => 'Mara Lindqvist', 'password' => 'siteline-demo'],
        );
    }
}
