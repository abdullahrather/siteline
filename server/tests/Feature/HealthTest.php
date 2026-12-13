<?php

use App\Operations\Alerts;
use App\Operations\Backups;
use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Mail\Transport\ArrayTransport;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Symfony\Component\Mime\Email;

beforeEach(function () {
    $this->realStorage = storage_path();
    $this->app->useStoragePath(sys_get_temp_dir().'/siteline-storage-'.Str::random(10));
    config([
        'services.operations.email' => 'ops@example.com',
        'broadcasting.default' => 'null',
        'filesystems.disks.local.root' => storage_path('app/private'),
    ]);
    Storage::forgetDisk('local');
});

afterEach(function () {
    File::deleteDirectory(storage_path());
    $this->app->useStoragePath($this->realStorage);
});

/**
 * The alert emails sent (by the array mailer of phpunit.xml), as [to, subject].
 *
 * @return list<array{string, string}>
 */
function alertsSent(): array
{
    $transport = app('mail.manager')->mailer()->getSymfonyTransport();
    assert($transport instanceof ArrayTransport);

    return $transport->messages()->map(function ($sent) {
        $email = $sent->getOriginalMessage();
        assert($email instanceof Email);

        return [$email->getTo()[0]->getAddress(), (string) $email->getSubject()];
    })->values()->all();
}

function backupFrom(string $when): void
{
    File::ensureDirectoryExists(Backups::folder());
    $path = Backups::folder().'/siteline-'.now()->modify($when)->format('Y-m-d-His').'.zip';
    File::put($path, 'zip');
    touch($path, now()->modify($when)->getTimestamp());
}

it('is well with a fresh backup', function () {
    backupFrom('-3 hours');

    $this->artisan('siteline:check-health')->expectsOutput('All is well.')->assertSuccessful();
    expect(alertsSent())->toBe([]);
});

it('alerts when there is no backup, or only an old one, once an hour', function () {
    Log::spy();

    expect(Alerts::check())->toBe(['backup' => 'There is no backup yet.']);
    backupFrom('-30 hours');
    expect(Alerts::check())->toBe(['backup' => 'The latest backup is 30 hours old.']);

    expect(alertsSent())->toBe([['ops@example.com', 'Siteline alert: There is no backup yet.']]);
    Log::shouldHaveReceived('warning')->with('Siteline alert: There is no backup yet.')->once();
    Log::shouldHaveReceived('warning')->with('Siteline alert: The latest backup is 30 hours old.')->once();
});

it('alerts when Reverb cannot be reached', function () {
    backupFrom('-1 hour');
    config([
        'broadcasting.default' => 'reverb',
        'broadcasting.connections.reverb.options.host' => '127.0.0.1',
        'broadcasting.connections.reverb.options.port' => '1', // nothing listens there
    ]);

    expect(Alerts::check())->toBe(['reverb' => "Reverb at 127.0.0.1:1 can't be reached, so screens don't update live."]);
});

it('only logs when no one is set to hear about it', function () {
    config(['services.operations.email' => null]);

    expect(Alerts::check())->toHaveKey('backup')
        ->and(alertsSent())->toBe([]);
});

it('emails about errors, once an hour for each place', function () {
    $errors = [];
    foreach (['Disk full', 'Disk full again'] as $message) {
        $errors[] = new RuntimeException($message); // the same place twice
    }
    [$first, $again] = $errors;
    Alerts::exception($first);
    Alerts::exception($again);
    Alerts::exception(new LogicException('Other'));

    $sent = alertsSent();
    expect($sent)->toHaveCount(2)
        ->and($sent[0][1])->toBe('Siteline alert: RuntimeException at tests/Feature/HealthTest.php:'.$first->getLine().': Disk full');
});

it('reports errors the app hits', function () {
    report(new RuntimeException('Something broke'));

    expect(alertsSent())->toHaveCount(1)
        ->and(alertsSent()[0][1])->toContain('Something broke');
});

it('answers /up when the database and storage work, and 500 when not', function () {
    config(['app.debug' => false]);
    $this->getJson('/up')->assertOk()->assertJson(['status' => 'up']);

    config([
        'database.connections.broken' => [...config('database.connections.pgsql'), 'host' => 'nowhere.invalid'],
        'database.default' => 'broken',
    ]);
    $this->getJson('/up')->assertServerError()->assertJson(['status' => 'down']);
    config(['database.default' => 'pgsql']);

    config(['filesystems.disks.local.root' => '/proc/siteline']); // can't be written
    Storage::forgetDisk('local');
    $this->getJson('/up')->assertServerError()->assertJson(['status' => 'down']);
});

it('backs up and prunes every night, and checks every five minutes', function () {
    $events = collect(app(Schedule::class)->events())->mapWithKeys(fn ($event) => [Str::after($event->command, 'artisan\' ') => $event->expression]);

    expect($events->all())->toBe([
        'siteline:backup' => '0 2 * * *',
        'siteline:check-health' => '*/5 * * * *',
        'siteline:prune-tokens' => '0 3 * * *',
    ]);
});
