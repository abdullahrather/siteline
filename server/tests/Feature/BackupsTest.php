<?php

use App\Models\Customer;
use App\Operations\Backups;
use Illuminate\Encryption\Encrypter;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * A database of its own, migrated, as the app's default connection: pg_dump and pg_restore
 * work on committed data in their own sessions, so they can't use the test's transaction.
 */
function scratchDatabase(): void
{
    $name = 'siteline_backup_'.Str::lower(Str::random(10));
    $base = config('database.connections.pgsql');
    config([
        'database.connections.maintenance' => [...$base, 'database' => 'postgres'],
        'database.connections.scratch' => [...$base, 'database' => $name],
    ]);
    DB::connection('maintenance')->statement("CREATE DATABASE {$name}");
    $GLOBALS['scratch_database'] = $name;
    config(['database.default' => 'scratch']);
    Artisan::call('migrate', ['--database' => 'scratch', '--force' => true]);
}

beforeEach(function () {
    // Backups go to storage/app/backups, so the app's storage folder is a temporary one here.
    $this->realStorage = storage_path();
    $this->app->useStoragePath(sys_get_temp_dir().'/siteline-storage-'.Str::random(10));
    config(['filesystems.disks.local.root' => storage_path('app/private')]);
    Storage::forgetDisk('local');
});

afterEach(function () {
    File::deleteDirectory(storage_path());
    $this->app->useStoragePath($this->realStorage);
    if (isset($GLOBALS['scratch_database'])) {
        config(['database.default' => 'pgsql']);
        DB::purge('scratch');
        DB::connection('maintenance')->statement("DROP DATABASE IF EXISTS {$GLOBALS['scratch_database']} WITH (FORCE)");
        DB::purge('maintenance');
        unset($GLOBALS['scratch_database']);
    }
});

it('restores the database and the stored files from a backup', function () {
    scratchDatabase();
    $customer = Customer::factory()->create(['name' => 'Hoffmann Bakery']);
    Storage::disk('local')->put('jobs/one/photos/board.jpg', 'jpeg bytes');

    $backup = Backups::create();

    $customer->delete();
    Customer::factory()->create(['name' => 'Greta Wolf']);
    Storage::disk('local')->put('jobs/one/photos/board.jpg', 'changed');
    Storage::disk('local')->put('jobs/two/signature.png', 'png bytes');

    Backups::restore($backup);

    expect(Customer::query()->pluck('name')->all())->toBe(['Hoffmann Bakery'])
        ->and(Storage::disk('local')->allFiles())->toBe(['jobs/one/photos/board.jpg'])
        ->and(Storage::disk('local')->get('jobs/one/photos/board.jpg'))->toBe('jpeg bytes')
        ->and(File::exists($backup))->toBeTrue();
});

it('encrypts the backup with the app key, and refuses one made with another key', function () {
    scratchDatabase();
    Storage::disk('local')->put('jobs/one/signature.png', 'png bytes');
    $backup = Backups::create();

    $zip = new ZipArchive;
    $zip->open($backup);
    expect($zip->statName('database.dump')['encryption_method'] ?? null)->toBe(ZipArchive::EM_AES_256)
        ->and($zip->statName('files/jobs/one/signature.png')['encryption_method'] ?? null)->toBe(ZipArchive::EM_AES_256)
        ->and($zip->getFromName('database.dump'))->toBeFalse();
    $zip->close();

    config(['app.key' => 'base64:'.base64_encode(Encrypter::generateKey('aes-256-cbc'))]);
    expect(fn () => Backups::restore($backup))->toThrow(RuntimeException::class, 'different APP_KEY');
});

it('keeps the latest two weeks of backups', function () {
    scratchDatabase();
    File::ensureDirectoryExists(Backups::folder());
    foreach (range(1, Backups::KEEP) as $day) {
        File::put(Backups::folder().sprintf('/siteline-2026-11-%02d-020000.zip', $day), 'old');
    }

    $newest = Backups::create();

    expect(Backups::all())->toHaveCount(Backups::KEEP)
        ->and(Backups::all()[0])->toEndWith('siteline-2026-11-02-020000.zip')
        ->and(Backups::all()[Backups::KEEP - 1])->toBe($newest);
});

it('backs up and restores from the command line', function () {
    scratchDatabase();
    Customer::factory()->create(['name' => 'Hoffmann Bakery']);

    $this->artisan('siteline:backup')->assertSuccessful();
    $backup = Backups::all()[0];
    Customer::query()->delete();

    $this->artisan('siteline:restore', ['backup' => $backup])
        ->expectsConfirmation("This replaces every company, job, photo and signature with what is in {$backup}. Continue?", 'no')
        ->assertFailed();
    expect(Customer::query()->count())->toBe(0);

    $this->artisan('siteline:restore', ['backup' => $backup, '--force' => true])->assertSuccessful();
    expect(Customer::query()->pluck('name')->all())->toBe(['Hoffmann Bakery']);
});

it('says when a file is not a backup', function () {
    expect(fn () => Backups::restore('/nowhere/siteline.zip'))->toThrow(RuntimeException::class, "isn't a backup");
});
