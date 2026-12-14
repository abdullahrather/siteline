<?php

use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use Illuminate\Http\Client\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;

function dictationJob(User $user, array $assignees = []): WorkOrder
{
    $job = WorkOrder::factory()->for(Site::factory()->for(Customer::factory()->for($user->company)))->create();
    $job->assignees()->attach($assignees);

    return $job;
}

/** Whisper hears [transcript]; Ollama answers [answer] as its JSON. */
function fakeDictation(string $transcript, array $answer): void
{
    Http::fake([
        'whisper.test/v1/audio/transcriptions' => Http::response(['text' => $transcript]),
        'ollama.test/api/chat' => Http::response(['message' => ['role' => 'assistant', 'content' => json_encode($answer)]]),
    ]);
}

/**
 * An upload named dictation.wav with [content]: by default a moment of silence, as the app
 * sends. A real file, as fake uploads take their type from the name, not the content.
 */
function recording(?string $content = null): UploadedFile
{
    $samples = str_repeat("\0", 3200);
    $content ??= 'RIFF'.pack('V', 36 + strlen($samples)).'WAVEfmt '
        .pack('VvvVVvv', 16, 1, 1, 16000, 32000, 2, 16).'data'.pack('V', strlen($samples)).$samples;
    $path = tempnam(sys_get_temp_dir(), 'dictation');
    file_put_contents($path, $content);

    return new UploadedFile($path, 'dictation.wav', null, null, true);
}

beforeEach(fn () => config([
    'services.dictation.whisper_url' => 'http://whisper.test',
    'services.dictation.ollama_url' => 'http://ollama.test',
]));

it('turns what a worker said into work notes and materials', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation(' I replaced four sockets and used six metres of cable. ', [
        'work_done' => ['We replaced four sockets.'],
        'still_open' => [],
        'materials' => [
            ['description' => 'Socket outlet', 'quantity' => 4, 'unit' => 'piece'],
            ['description' => 'Cable', 'quantity' => 6, 'unit' => 'metre'],
        ],
    ]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])
        ->assertOk()
        ->assertExactJson(['data' => [
            'transcript' => 'I replaced four sockets and used six metres of cable.',
            'work_notes' => 'We replaced four sockets.',
            'materials' => [
                ['description' => 'Socket outlet', 'quantity' => 4, 'unit' => 'piece'],
                ['description' => 'Cable', 'quantity' => 6, 'unit' => 'metre'],
            ],
        ]]);

    Http::assertSent(fn (Request $request) => $request->url() === 'http://whisper.test/v1/audio/transcriptions'
        && collect($request->data())->contains(fn ($part) => $part['name'] === 'language' && $part['contents'] === 'en'));
    Http::assertSent(function (Request $request) {
        if ($request->url() !== 'http://ollama.test/api/chat') {
            return false;
        }

        return $request['model'] === 'qwen3.5:9b'
            && $request['think'] === false
            && $request['messages'][1]['content'] === 'I replaced four sockets and used six metres of cable.'
            && str_contains($request['messages'][0]['content'], 'Write in English.')
            && $request['format']['properties']['materials']['items']['properties']['unit']['enum'] === ['piece', 'metre', 'square_metre', 'cubic_metre', 'kilogram', 'litre'];
    });
});

it('asks for the notes in German when the app is in German', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('Vier Steckdosen getauscht.', ['work_done' => ['Wir haben vier Steckdosen getauscht.'], 'still_open' => [], 'materials' => []]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'de'])
        ->assertOk()
        ->assertJsonPath('data.work_notes', 'Wir haben vier Steckdosen getauscht.');

    Http::assertSent(fn (Request $request) => $request->url() === 'http://ollama.test/api/chat'
        && str_contains($request['messages'][0]['content'], 'Write in German.'));
});

it('counts the parts a worker installed as materials, one piece when no number is said', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('Installed a breaker.', ['work_done' => ['We installed a breaker.'], 'still_open' => [], 'materials' => []]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])->assertOk();

    Http::assertSent(fn (Request $request) => $request->url() === 'http://ollama.test/api/chat'
        && str_contains($request['messages'][0]['content'], 'used, installed, fitted, mounted or replaced')
        && str_contains($request['messages'][0]['content'], 'is 1 piece'));
});

it('writes each task, then what is still open in its own paragraph', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('Sockets done, circuits tested, cover plate still missing.', [
        'work_done' => [' We replaced four sockets. ', 'We tested every circuit.', ''],
        'still_open' => ['The cover plate in the hallway is still missing.'],
        'materials' => [],
    ]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])
        ->assertOk()
        ->assertJsonPath('data.work_notes', "We replaced four sockets. We tested every circuit.\n\nThe cover plate in the hallway is still missing.");

    Http::assertSent(fn (Request $request) => $request->url() !== 'http://ollama.test/api/chat'
        || $request['format']['required'] === ['work_done', 'still_open', 'materials']);
});

it('drops material lines the app could not save', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('Lots of things.', [
        'work_done' => ['Done.'],
        'still_open' => [],
        'materials' => [
            ['description' => 'Cable', 'quantity' => 2.12345, 'unit' => 'metre'],
            ['description' => '', 'quantity' => 1, 'unit' => 'piece'],
            ['description' => 'Nothing', 'quantity' => 0, 'unit' => 'piece'],
            ['description' => 'Labour', 'quantity' => 2, 'unit' => 'hour'],
            ['description' => 'Mystery', 'quantity' => 1, 'unit' => 'bucket'],
            'not even an object',
        ],
    ]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])
        ->assertOk()
        ->assertJsonPath('data.materials', [['description' => 'Cable', 'quantity' => 2.123, 'unit' => 'metre']]);
});

it('says when nothing could be heard', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('   ', ['work_done' => [], 'still_open' => [], 'materials' => []]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'], ['Accept' => 'application/json'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('audio');
    Http::assertSentCount(1); // Ollama isn't asked.
});

it('answers 503 when dictation is off', function () {
    config(['services.dictation.ollama_url' => null]);
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    Http::fake();

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])
        ->assertServiceUnavailable();
    $this->getJson('/api/me')->assertJsonPath('user.can_dictate', false);
    Http::assertNothingSent();
});

it('answers 503 when Whisper or Ollama fails', function (array $responses) {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    Http::fake($responses);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])
        ->assertServiceUnavailable()
        ->assertJsonPath('message', 'Dictation is not available right now.');
})->with([
    'Whisper down' => [fn () => ['whisper.test/*' => Http::failedConnection()]],
    'Whisper error' => [fn () => ['whisper.test/*' => Http::response('model missing', 500)]],
    'Ollama down' => [fn () => ['whisper.test/*' => Http::response(['text' => 'Done.']), 'ollama.test/*' => Http::failedConnection()]],
    'Ollama not JSON' => [fn () => ['whisper.test/*' => Http::response(['text' => 'Done.']), 'ollama.test/*' => Http::response(['message' => ['content' => 'Sure! Here you go']])]],
    'Ollama other shape' => [fn () => ['whisper.test/*' => Http::response(['text' => 'Done.']), 'ollama.test/*' => Http::response(['message' => ['content' => json_encode(['work_notes' => 'Done.', 'materials' => []])]])]],
]);

it('tells the app that dictation is on', function () {
    member(Role::Office);

    $this->getJson('/api/me')->assertJsonPath('user.can_dictate', true);
    $this->getJson('/api/team')->assertJsonMissingPath('data.0.can_dictate');
});

it('hides jobs a worker is not assigned to', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker);
    Http::fake();

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])->assertNotFound();
    Http::assertNothingSent();
});

it('takes only WAV recordings', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    Http::fake();

    $this->postJson("/api/jobs/{$job->id}/dictation", [
        'audio' => recording('<?php echo "not audio";'),
        'language' => 'en',
    ])->assertUnprocessable()->assertJsonValidationErrors('audio');
    Http::assertNothingSent();
});

it('lets each person dictate six times a minute', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('Done.', ['work_done' => ['Done.'], 'still_open' => [], 'materials' => []]);

    foreach (range(1, 6) as $attempt) {
        $this->postJson("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])->assertOk();
    }
    $this->postJson("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])->assertTooManyRequests();
});

it('needs a recording and one of the app\'s languages', function () {
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);

    $this->postJson("/api/jobs/{$job->id}/dictation", ['language' => 'fr'])
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['audio', 'language']);
});
