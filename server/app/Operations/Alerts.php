<?php

namespace App\Operations;

use Illuminate\Mail\Message;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Throwable;

/**
 * Tells whoever runs the server when something goes wrong: an old or missing backup, Reverb
 * down, or an error. Each kind of problem is logged, and emailed to OPERATIONS_EMAIL when it
 * is set, at most once an hour.
 */
class Alerts
{
    /** Hours after which the latest backup counts as too old (a day, and some slack). */
    public const int BACKUP_HOURS = 26;

    /**
     * Checks backups and Reverb, alerts about what is wrong and gives it back.
     *
     * @return array<string, string> each problem by kind
     */
    public static function check(): array
    {
        $problems = [];

        $backups = Backups::all();
        $latest = $backups === [] ? false : filemtime($backups[count($backups) - 1]);
        if ($latest === false) {
            $problems['backup'] = 'There is no backup yet.';
        } elseif ($latest < now()->subHours(self::BACKUP_HOURS)->getTimestamp()) {
            $hours = intdiv(now()->getTimestamp() - $latest, 3600);
            $problems['backup'] = "The latest backup is {$hours} hours old.";
        }

        if (config('broadcasting.default') === 'reverb') {
            $host = config('broadcasting.connections.reverb.options.host');
            $host = is_string($host) && $host !== '' ? $host : 'localhost';
            // A number from .env comes as text.
            $port = config('broadcasting.connections.reverb.options.port');
            $port = is_numeric($port) ? (int) $port : 443;
            $socket = @stream_socket_client("tcp://{$host}:{$port}", $code, $error, 3);
            if ($socket === false) {
                $problems['reverb'] = "Reverb at {$host}:{$port} can't be reached, so screens don't update live.";
            } else {
                fclose($socket);
            }
        }

        foreach ($problems as $kind => $text) {
            self::send($kind, $text);
        }

        return $problems;
    }

    /** An error the app reported: one alert an hour for each place it happens. */
    public static function exception(Throwable $e): void
    {
        $place = Str::after($e->getFile(), base_path().'/').':'.$e->getLine();
        self::send('exception:'.md5($e::class.$place), $e::class." at {$place}: ".Str::limit($e->getMessage(), 300), log: false);
    }

    /** @param bool $log false for errors, which Laravel logs itself */
    private static function send(string $kind, string $text, bool $log = true): void
    {
        if ($log) {
            Log::warning("Siteline alert: {$text}");
        }
        $to = config('services.operations.email');
        if (! is_string($to) || $to === '') {
            return;
        }
        $key = "operations:alert:{$kind}";
        try {
            if (! Cache::add($key, true, now()->addHour())) {
                return;
            }
            Mail::raw($text."\n\nSent by ".config()->string('app.url'), fn (Message $message) => $message->to($to)->subject('Siteline alert: '.Str::limit($text, 100)));
        } catch (Throwable) {
            // An alert that can't go out mustn't become an error of its own; the next check tries again.
            try {
                Cache::forget($key);
            } catch (Throwable) {
            }
        }
    }
}
