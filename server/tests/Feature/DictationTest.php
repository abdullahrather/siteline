<?php

use Anthropic\Client;
use App\Enums\Role;
use App\Models\Customer;
use App\Models\Site;
use App\Models\User;
use App\Models\WorkOrder;
use GuzzleHttp\Handler\MockHandler;
use GuzzleHttp\HandlerStack;
use GuzzleHttp\Middleware;
use GuzzleHttp\Psr7\Response;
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

/**
 * Claude, answering [responses] in order (a number is that HTTP status), through the real SDK.
 * Returns the requests it received.
 */
function fakeClaude(array $responses): ArrayObject
{
    $sent = new ArrayObject;
    $stack = HandlerStack::create(new MockHandler(array_map(
        fn ($response) => is_int($response)
            ? new Response($response, ['content-type' => 'application/json'], json_encode(['type' => 'error', 'error' => ['type' => 'invalid_request_error', 'message' => 'Scripted failure.']]))
            : new Response(200, ['content-type' => 'application/json'], json_encode($response)),
        $responses,
    )));
    $stack->push(Middleware::history($sent));
    app()->instance(Client::class, new Client(apiKey: 'test-key', requestOptions: [
        'transporter' => new GuzzleHttp\Client(['handler' => $stack]),
        'maxRetries' => 0,
    ]));

    return $sent;
}

function claudeAnswer(array $answer, string $stopReason = 'end_turn'): array
{
    return [
        'id' => 'msg_test', 'type' => 'message', 'role' => 'assistant', 'model' => 'claude-opus-5-5',
        'content' => $stopReason === 'refusal' ? [] : [['type' => 'text', 'text' => json_encode($answer)]],
        'stop_reason' => $stopReason, 'stop_sequence' => null,
        'usage' => ['input_tokens' => 120, 'output_tokens' => 40],
    ];
}

describe('with Claude', function () {
    beforeEach(fn () => config([
        'services.dictation.provider' => 'anthropic',
        'services.dictation.ollama_url' => null,
        'services.dictation.anthropic_key' => 'test-key',
    ]));

    it('has Claude write the notes, held to the schema, with a fallback model', function () {
        $worker = member(Role::Worker);
        $job = dictationJob($worker, [$worker->id]);
        Http::fake(['whisper.test/*' => Http::response(['text' => 'Ich habe zwei Leuchten montiert.'])]);
        $sent = fakeClaude([claudeAnswer([
            'work_done' => ['Wir haben zwei Leuchten montiert.'],
            'still_open' => [],
            'materials' => [['description' => 'Leuchte', 'quantity' => 2, 'unit' => 'piece']],
        ])]);

        $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'de'])
            ->assertOk()
            ->assertJsonPath('data.work_notes', 'Wir haben zwei Leuchten montiert.')
            ->assertJsonPath('data.materials.0.description', 'Leuchte');

        $request = $sent[0]['request'];
        $body = json_decode((string) $request->getBody(), true);
        expect($request->getHeaderLine('Authorization'))->toBe('Bearer test-key')
            ->and($request->getHeaderLine('anthropic-beta'))->toContain('server-side-fallback-2026-07-01')
            ->and($body['model'])->toBe('claude-opus-5-5')
            ->and($body['fallbacks'])->toBe('default')
            ->and($body['messages'][0]['content'])->toBe('Ich habe zwei Leuchten montiert.')
            ->and($body['system'])->toContain('Write in German.')
            ->and($body['output_config']['format']['schema']['additionalProperties'])->toBeFalse();
        Http::assertNotSent(fn (Request $request) => str_contains($request->url(), 'ollama'));
    });

    it('answers 503 when Claude declines or fails', function (array $responses) {
        $worker = member(Role::Worker);
        $job = dictationJob($worker, [$worker->id]);
        Http::fake(['whisper.test/*' => Http::response(['text' => 'Done.'])]);
        fakeClaude($responses);

        $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])
            ->assertServiceUnavailable()
            ->assertJsonPath('message', 'Dictation is not available right now.');
    })->with([
        'declined' => [fn () => [claudeAnswer([], 'refusal')]],
        'error' => [fn () => [400]],
    ]);

    it('is on with a Claude key and no Ollama, and off without the key', function () {
        member(Role::Office);
        $this->getJson('/api/me')->assertJsonPath('user.can_dictate', true);

        config(['services.dictation.anthropic_key' => null]);
        $this->getJson('/api/me')->assertJsonPath('user.can_dictate', false);
    });
});

it('sends the speech-to-text key to a hosted server', function () {
    config(['services.dictation.whisper_key' => 'stt-key']);
    $worker = member(Role::Worker);
    $job = dictationJob($worker, [$worker->id]);
    fakeDictation('Done.', ['work_done' => ['We are done.'], 'still_open' => [], 'materials' => []]);

    $this->post("/api/jobs/{$job->id}/dictation", ['audio' => recording(), 'language' => 'en'])->assertOk();

    Http::assertSent(fn (Request $request) => str_contains($request->url(), '/v1/audio/transcriptions')
        && $request->hasHeader('Authorization', 'Bearer stt-key'));
});
