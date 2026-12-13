<?php

use App\Enums\JobStatus;
use App\Models\Customer;
use App\Models\User;
use App\Models\WorkOrder;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Support\Facades\Storage;

it('seeds a fictional company whose finished jobs have notes and a signature', function () {
    Storage::fake('local');

    $this->seed(DatabaseSeeder::class);

    $done = WorkOrder::query()->where('status', JobStatus::Done)->get();
    expect($done)->toHaveCount(2)
        ->and($done->every(fn (WorkOrder $job) => filled($job->work_notes)))->toBeTrue();

    $kitchen = $done->firstWhere('title', 'Replace kitchen sockets');
    // 08:00 in Berlin, whatever the time of year.
    expect($kitchen?->starts_at->setTimezone('Europe/Berlin')->format('H:i'))->toBe('08:00');
    expect($kitchen?->signed_by)->toBe('Anna Hoffmann');
    $png = Storage::disk('local')->get((string) $kitchen?->signature_path);
    expect(getimagesizefromstring((string) $png))->toMatchArray([0 => 600, 1 => 200, 'mime' => 'image/png']);

    // Only made-up addresses: example.com, or domains ending in .example.
    $emails = User::query()->pluck('email')->merge(Customer::query()->pluck('email'));
    expect($emails->reject(fn ($email) => preg_match('/@(example\.com|[a-z0-9-]+\.example)$/', (string) $email)))->toBeEmpty();
});

it('can run twice without duplicating anything', function () {
    Storage::fake('local');

    $this->seed(DatabaseSeeder::class);
    $this->seed(DatabaseSeeder::class);

    expect(WorkOrder::query()->count())->toBe(10)
        ->and(User::query()->count())->toBe(4);
});
