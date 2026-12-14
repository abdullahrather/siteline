<?php

namespace App\Services;

use Anthropic\Beta\Messages\BetaTextBlock;
use Anthropic\Client;
use Anthropic\Core\Exceptions\APIException;
use App\Enums\Unit;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\RequestException;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use RuntimeException;

/**
 * Turns what a worker said about a job into work notes and the materials they used: a speech-to-text
 * server writes down the words, and a model sorts them: a local Ollama, or Claude
 * (config/services.php). Nothing is saved; the worker checks the result first.
 */
class Dictation
{
    public static function enabled(): bool
    {
        $sorter = config('services.dictation.provider') === 'anthropic'
            ? config('services.dictation.anthropic_key')
            : config('services.dictation.ollama_url');

        return filled(config('services.dictation.whisper_url')) && filled($sorter);
    }

    /**
     * What was said, in [language] ("en" or "de").
     *
     * @throws RuntimeException when the Whisper server can't be reached or fails.
     */
    public function transcribe(UploadedFile $audio, string $language): string
    {
        try {
            $key = config('services.dictation.whisper_key');
            $text = Http::baseUrl(config()->string('services.dictation.whisper_url'))
                ->timeout(config()->integer('services.dictation.timeout'))
                ->when(is_string($key) && $key !== '', fn ($request) => $request->withToken(is_string($key) ? $key : ''))
                ->attach('file', (string) $audio->getContent(), $audio->getClientOriginalName() ?: 'dictation.webm')
                ->post('/v1/audio/transcriptions', [
                    'model' => config('services.dictation.whisper_model'),
                    'language' => $language,
                ])
                ->throw()
                ->json('text');
        } catch (ConnectionException|RequestException $exception) {
            throw new RuntimeException('Whisper is not reachable.', previous: $exception);
        }

        return trim(is_string($text) ? $text : '');
    }

    /**
     * Work notes and materials from [transcript], in [language].
     *
     * @return array{work_notes: string, materials: list<array{description: string, quantity: float, unit: Unit}>}
     *
     * @throws RuntimeException when the model can't be reached, fails, or answers in another shape.
     */
    public function sort(string $transcript, string $language): array
    {
        $units = [];
        foreach (Unit::cases() as $unit) {
            if ($unit !== Unit::Hour) {
                $units[] = $unit->value;
            }
        }
        $schema = [
            'type' => 'object',
            'properties' => [
                'work_done' => ['type' => 'array', 'items' => ['type' => 'string']],
                'still_open' => ['type' => 'array', 'items' => ['type' => 'string']],
                'materials' => ['type' => 'array', 'items' => [
                    'type' => 'object',
                    'properties' => [
                        'description' => ['type' => 'string'],
                        'quantity' => ['type' => 'number'],
                        'unit' => ['type' => 'string', 'enum' => $units],
                    ],
                    'required' => ['description', 'quantity', 'unit'],
                    'additionalProperties' => false,
                ]],
            ],
            'required' => ['work_done', 'still_open', 'materials'],
            'additionalProperties' => false,
        ];
        // Separate lists make the model keep each task and each open item; one summary dropped some.
        $instructions = 'You turn what a tradesperson said about a job into parts of the job report. '
            .'work_done: one short sentence per task they say they did, in the first person plural ("we"). '
            .'still_open: anything they say is missing, still to do or to follow up, one short sentence each; '
            .'empty if nothing. Keep every fact they said and add none. '
            .'materials: each material or part they say they used, installed, fitted, mounted or replaced, with its '
            .'quantity and unit; a part without a number, such as "a breaker", is 1 piece. Leave out tools, and anything '
            .'only planned or still missing. '
            .'Write in '.($language === 'de' ? 'German' : 'English').'.';

        $content = config('services.dictation.provider') === 'anthropic'
            ? $this->askClaude($instructions, $transcript, $schema)
            : $this->askOllama($instructions, $transcript, $schema);

        $answer = is_string($content) ? json_decode($content, true) : null;
        if (! is_array($answer) || ! is_array($answer['work_done'] ?? null) || ! is_array($answer['still_open'] ?? null) || ! is_array($answer['materials'] ?? null)) {
            throw new RuntimeException('The model answered in another shape.');
        }

        // What was done in one paragraph, what is still open in the next.
        $sentences = fn (array $lines) => implode(' ', array_filter(array_map(fn ($line) => is_string($line) ? trim($line) : '', $lines)));
        $workNotes = trim($sentences($answer['work_done'])."\n\n".$sentences($answer['still_open']));

        // Only lines the app can save, as PUT /api/materials/{id} checks them.
        $materials = [];
        foreach ($answer['materials'] as $material) {
            $description = is_array($material) && is_string($material['description'] ?? null) ? trim($material['description']) : '';
            $quantity = is_array($material) && is_numeric($material['quantity'] ?? null) ? round((float) $material['quantity'], 3) : 0.0;
            $unit = is_array($material) && is_string($material['unit'] ?? null) ? Unit::tryFrom($material['unit']) : null;
            if ($description !== '' && $quantity > 0 && $quantity <= 999999999 && $unit !== null && $unit !== Unit::Hour) {
                $materials[] = ['description' => mb_substr($description, 0, 255), 'quantity' => $quantity, 'unit' => $unit];
            }
        }

        return ['work_notes' => $workNotes, 'materials' => $materials];
    }

    /**
     * Claude's JSON answer, held to [schema] by structured outputs. A request Claude declines
     * is retried on another Claude model, server-side.
     *
     * @param  array<string, mixed>  $schema
     */
    private function askClaude(string $instructions, string $transcript, array $schema): ?string
    {
        try {
            $message = app(Client::class)->beta->messages->create(
                model: config()->string('services.dictation.anthropic_model'),
                maxTokens: 16000,
                system: $instructions,
                messages: [['role' => 'user', 'content' => $transcript]],
                outputConfig: ['format' => ['type' => 'json_schema', 'schema' => $schema]],
                betas: ['server-side-fallback-2026-07-01'],
                fallbacks: 'default',
            );
        } catch (APIException $exception) {
            throw new RuntimeException('Claude is not reachable.', previous: $exception);
        }
        if ($message->stopReason === 'refusal') {
            throw new RuntimeException('Claude declined.');
        }
        foreach ($message->content as $block) {
            if ($block instanceof BetaTextBlock) {
                return $block->text;
            }
        }

        return null;
    }

    /** @param  array<string, mixed>  $schema */
    private function askOllama(string $instructions, string $transcript, array $schema): ?string
    {
        try {
            $content = Http::baseUrl(config()->string('services.dictation.ollama_url'))
                ->timeout(config()->integer('services.dictation.timeout'))
                ->post('/api/chat', [
                    'model' => config('services.dictation.ollama_model'),
                    'stream' => false,
                    'think' => false,
                    'format' => $schema,
                    'options' => ['temperature' => 0],
                    'messages' => [
                        ['role' => 'system', 'content' => $instructions],
                        ['role' => 'user', 'content' => $transcript],
                    ],
                ])
                ->throw()
                ->json('message.content');
        } catch (ConnectionException|RequestException $exception) {
            throw new RuntimeException('Ollama is not reachable.', previous: $exception);
        }

        return is_string($content) ? $content : null;
    }
}
