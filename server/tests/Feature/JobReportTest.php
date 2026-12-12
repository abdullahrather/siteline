<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Smalot\PdfParser\Parser;

function reportJob(User $user, array $assignees = []): WorkOrder
{
    $site = Site::factory()->for(Customer::factory()->for($user->company)->state(['name' => 'Greta Schulz']))
        ->create(['street' => 'Birkenweg 7', 'postal_code' => '14167', 'city' => 'Berlin']);
    $job = WorkOrder::factory()->for($site)->create([
        'title' => 'Replace fuse board',
        'starts_at' => '2026-12-14 07:00:00',
        'ends_at' => '2026-12-14 09:00:00',
    ]);
    $job->assignees()->attach($assignees);

    return $job;
}

/** The PDF's text, from its content streams. */
function pdfText(string $pdf): string
{
    $parser = new Parser;

    return $parser->parseContent($pdf)->getText();
}

beforeEach(fn () => Storage::fake('local'));

it('makes a report with everything done on the job', function () {
    $worker = member(Role::Worker);
    $job = reportJob($worker, [$worker->id]);
    $job->replaceChecklist([['label' => 'Switch off mains'], ['label' => 'Fit new board']]);
    $job->checklistItems()->first()->forceFill(['done' => true])->save();
    $job->timeEntries()->forceCreate(['user_id' => $worker->id, 'started_at' => '2026-12-14 07:05:00', 'ended_at' => '2026-12-14 08:20:00']);
    $this->post("/api/jobs/{$job->id}/photos", ['id' => (string) Str::uuid(), 'taken_at' => '2026-12-14T08:00:00Z', 'photo' => fakeImage('board.jpg')]);
    $this->post("/api/jobs/{$job->id}/signature", ['name' => 'Greta Schulz', 'signed_at' => '2026-12-14T08:25:00Z', 'signature' => fakeImage('signature.png')]);

    $response = $this->get("/api/jobs/{$job->id}/report")
        ->assertOk()
        ->assertHeader('Content-Type', 'application/pdf')
        ->assertDownload('replace-fuse-board.pdf');

    $text = pdfText($response->getContent());
    expect($text)
        ->toContain('Job report', 'Replace fuse board', 'Greta Schulz', 'Birkenweg 7, 14167 Berlin')
        ->toContain('☑', 'Switch off mains', '☐', 'Fit new board')
        ->toContain('1 h 15 min', 'Signed by Greta Schulz');
});

it('writes the report in German, with times in the company\'s time zone', function () {
    $worker = member(Role::Worker);
    $worker->company->update(['timezone' => 'Europe/Berlin']);
    $job = reportJob($worker, [$worker->id]);

    $text = pdfText($this->get("/api/jobs/{$job->id}/report?locale=de")->assertOk()->getContent());

    expect($text)->toContain('Arbeitsbericht', 'Nicht unterschrieben.', '08:00 – 10:00');
});

it('lists the materials used, in the report\'s language', function () {
    $worker = member(Role::Worker);
    $job = reportJob($worker, [$worker->id]);
    $job->materials()->forceCreate(['user_id' => $worker->id, 'description' => 'Installation cable', 'quantity' => '12.5', 'unit' => 'metre']);
    $job->materials()->forceCreate(['user_id' => $worker->id, 'description' => 'Socket outlet', 'quantity' => '4', 'unit' => 'piece']);

    expect(pdfText($this->get("/api/jobs/{$job->id}/report")->getContent()))
        ->toContain('Materials used', 'Installation cable', '12.5', 'Socket outlet', 'pcs');
    expect(pdfText($this->get("/api/jobs/{$job->id}/report?locale=de")->getContent()))
        ->toContain('Verwendetes Material', '12,5', 'Stk.');
});

it('hides the report of jobs a worker is not assigned to', function () {
    $worker = member(Role::Worker);
    $job = reportJob($worker);

    $this->getJson("/api/jobs/{$job->id}/report")->assertNotFound();
});

it('accepts only the app\'s languages', function () {
    $office = member(Role::Office);
    $job = reportJob($office);

    $this->getJson("/api/jobs/{$job->id}/report?locale=fr")->assertUnprocessable();
});
