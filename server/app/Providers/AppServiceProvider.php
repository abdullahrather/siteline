<?php

namespace App\Providers;

use Anthropic\Client;
use Dedoc\Scramble\Scramble;
use Dedoc\Scramble\Support\Generator\OpenApi;
use Dedoc\Scramble\Support\Generator\SecuritySchemes\HttpSecurityScheme;
use GuzzleHttp\Client as GuzzleClient;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Foundation\Events\DiagnosingHealth;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\ServiceProvider;
use RuntimeException;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        // Claude, for dictation when DICTATION_PROVIDER is anthropic, with the runner's own key.
        $this->app->bind(Client::class, function () {
            $key = config('services.dictation.anthropic_key');

            return new Client(
                apiKey: is_string($key) ? $key : null,
                requestOptions: ['transporter' => new GuzzleClient(['timeout' => config()->integer('services.dictation.timeout')])],
            );
        });
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Record IDs are UUIDs; anything else is not found, instead of a database error.
        foreach (['customer', 'site', 'job', 'item', 'entry', 'photo'] as $parameter) {
            Route::pattern($parameter, '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}');
        }

        // The API docs show that requests carry the device token from /login.
        Scramble::configure()->withDocumentTransformers(fn (OpenApi $openApi) => $openApi
            ->secure((new HttpSecurityScheme('bearer'))->as('http')));

        // Outside production, loading a relation that wasn't eager-loaded is an error, so a list
        // can't quietly run one query per row.
        Model::preventLazyLoading(! $this->app->isProduction());

        // GET /up answers 500 when the database or file storage doesn't work, for uptime monitors.
        Event::listen(DiagnosingHealth::class, function () {
            DB::select('select 1');
            $disk = Storage::disk('local');
            if (! $disk->put('health-check', 'ok') || ! $disk->delete('health-check')) {
                throw new RuntimeException('File storage is not writable.');
            }
        });

        // Five sign-in attempts a minute for each email address from each network address.
        RateLimiter::for('login', fn (Request $request) => Limit::perMinute(5)
            ->by($request->string('email')->lower()->value().'|'.$request->ip()));

        // Per person: plenty for a device sending a day's offline changes at once, and a stop for
        // a script hammering the API. Dictation keeps Whisper and Ollama busy, so it gets less.
        $person = fn (Request $request): string => (string) ($request->user()->id ?? $request->ip());
        RateLimiter::for('api', fn (Request $request) => Limit::perMinute(300)->by($person($request)));
        RateLimiter::for('dictation', fn (Request $request) => Limit::perMinute(6)->by($person($request)));
    }
}
