<?php

use App\Operations\Alerts;
use App\Operations\Backups;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;
use Laravel\Sanctum\PersonalAccessToken;

// The database and the stored photos and signatures, kept for two weeks (see App\Operations\Backups).
Artisan::command('siteline:backup', function (): int {
    $this->info('Backed up to '.Backups::create());

    return 0;
})->purpose('Back up the database and the stored files');

Artisan::command('siteline:restore {backup : The backup file, such as storage/app/backups/siteline-2026-12-14-020000.zip} {--force : Don\'t ask first}', function (string $backup): int {
    if (! $this->option('force') && ! $this->confirm("This replaces every company, job, photo and signature with what is in {$backup}. Continue?")) {
        return 1;
    }
    Backups::restore($backup);
    $this->info("Restored {$backup}.");

    return 0;
})->purpose('Replace the database and the stored files with a backup');

// Backups and Reverb, with an email to OPERATIONS_EMAIL about what is wrong.
Artisan::command('siteline:check-health', function (): int {
    $problems = Alerts::check();
    foreach ($problems as $text) {
        $this->warn($text);
    }
    if ($problems === []) {
        $this->info('All is well.');
    }

    return 0;
})->purpose('Check backups and Reverb, and email OPERATIONS_EMAIL about problems');

// A device that hasn't used its token for 90 days, such as a lost phone, has to sign in again.
Artisan::command('siteline:prune-tokens', function (): int {
    /** @var int $pruned */
    $pruned = PersonalAccessToken::query()
        ->where(fn ($query) => $query->where('last_used_at', '<', now()->subDays(90))
            ->orWhere(fn ($never) => $never->whereNull('last_used_at')->where('created_at', '<', now()->subDays(90))))
        ->delete();
    $this->info("Signed out {$pruned} unused devices.");

    return 0;
})->purpose('Sign out devices that have not been used for 90 days');

// The scheduler service in compose.yaml runs these.
Schedule::command('siteline:backup')->dailyAt('02:00');
Schedule::command('siteline:check-health')->everyFiveMinutes();
Schedule::command('siteline:prune-tokens')->dailyAt('03:00');
