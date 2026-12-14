<?php

namespace App\Services;

use App\Enums\Unit;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\RequestException;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use RuntimeException;

/**
 * Turns what a worker said about a job into work notes and the materials they used: a Whisper
 * server writes down the words, and Ollama sorts them. Both run locally (config/services.php).
 * Nothing is saved; the worker checks the result first.
 */
class Dictation
{
    public static function enabled(): bool
    {
        return filled(config('services.dictation.whisper_url')) && filled(config('services.dictation.ollama_url'));
    }

    /**
     * What was said, in [language] ("en" or "de").
     *
     * @throws RuntimeException when the Whisper server can't be reached or fails.
     */
    public function transcribe(UploadedFile $audio, string $language): string
    {
        try {
            $text = Http::baseUrl(config()->string('services.dictation.whisper_url'))
                ->timeout(config()->integer('services.dictation.timeout'))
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
     * @throws RuntimeException when Ollama can't be reached, fails, or answers in another shape.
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
                ]],
            ],
            'required' => ['work_done', 'still_open', 'materials'],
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

        $answer = is_string($content) ? json_decode($content, true) : null;
        if (! is_array($answer) || ! is_array($answer['work_done'] ?? null) || ! is_array($answer['still_open'] ?? null) || ! is_array($answer['materials'] ?? null)) {
            throw new RuntimeException('Ollama answered in another shape.');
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
}
