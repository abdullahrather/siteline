<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\JobPhoto;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

function photoJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

function upload(WorkOrder $job, ?string $id = null, ?UploadedFile $file = null)
{
    return test()->post("/api/jobs/{$job->id}/photos", [
        'id' => $id ?? (string) Str::uuid(),
        'taken_at' => '2026-12-14T08:30:00Z',
        'photo' => $file ?? fakeImage('board.jpg'),
    ], ['Accept' => 'application/json']);
}

beforeEach(fn () => Storage::fake('local'));

it('uploads a photo with the ID from the device', function () {
    $worker = member(Role::Worker);
    $job = photoJob($worker, [$worker->id]);
    $id = (string) Str::uuid();

    upload($job, $id)
        ->assertOk()
        ->assertJsonPath('data.photos.0.id', $id)
        ->assertJsonPath('data.photos.0.user.name', $worker->name)
        ->assertJsonPath('data.photos.0.taken_at', '2026-12-14T08:30:00.000000Z');

    Storage::disk('local')->assertExists("jobs/{$job->id}/photos/{$id}.jpg");
});

it('keeps one photo when the same upload arrives twice', function () {
    $worker = member(Role::Worker);
    $job = photoJob($worker, [$worker->id]);
    $id = (string) Str::uuid();

    upload($job, $id)->assertOk();
    upload($job, $id)->assertOk()->assertJsonCount(1, 'data.photos');

    expect(JobPhoto::count())->toBe(1);
});

it('keeps a photo on its job', function () {
    $worker = member(Role::Worker);
    $job = photoJob($worker, [$worker->id]);
    $id = (string) Str::uuid();
    upload($job, $id);

    upload(photoJob($worker, [$worker->id]), $id)->assertConflict();
});

it('accepts only images', function () {
    $worker = member(Role::Worker);
    $job = photoJob($worker, [$worker->id]);

    upload($job, file: UploadedFile::fake()->create('notes.pdf', 10, 'application/pdf'))
        ->assertUnprocessable()
        ->assertJsonValidationErrors('photo');
});

it('hides jobs and photos from workers not assigned to them', function () {
    $worker = member(Role::Worker);
    $job = photoJob($worker);
    upload($job)->assertNotFound();

    $office = User::factory()->role(Role::Office)->create(['company_id' => $worker->company_id]);
    $this->actingAs($office);
    $id = (string) Str::uuid();
    upload($job, $id)->assertOk();

    $this->actingAs($worker)->get("/api/photos/{$id}")->assertNotFound();
});

it('shows the photo to everyone who sees the job', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = photoJob($office, [$worker->id]);
    $id = (string) Str::uuid();
    upload($job, $id);

    $this->actingAs($worker)->get("/api/photos/{$id}")
        ->assertOk()
        ->assertHeader('Content-Type', 'image/jpeg');
});

it('lets people delete only their own photos, twice is fine', function () {
    $office = member(Role::Office);
    $worker = User::factory()->role(Role::Worker)->create(['company_id' => $office->company_id]);
    $job = photoJob($office, [$worker->id]);
    $id = (string) Str::uuid();
    upload($job, $id);

    $this->actingAs($worker)->deleteJson("/api/photos/{$id}")->assertNotFound();
    $this->actingAs($office)->deleteJson("/api/photos/{$id}")->assertNoContent();
    $this->deleteJson("/api/photos/{$id}")->assertNoContent();

    expect(JobPhoto::count())->toBe(0);
    Storage::disk('local')->assertMissing("jobs/{$job->id}/photos/{$id}.jpg");
});

it('removes the files with the job', function () {
    $office = member(Role::Office);
    $job = photoJob($office);
    upload($job);

    $this->deleteJson("/api/jobs/{$job->id}")->assertNoContent();

    Storage::disk('local')->assertMissing("jobs/{$job->id}");
});
