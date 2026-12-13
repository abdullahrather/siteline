<?php

namespace App\Providers;

use Dedoc\Scramble\Scramble;
use Dedoc\Scramble\Support\Generator\OpenApi;
use Dedoc\Scramble\Support\Generator\SecuritySchemes\HttpSecurityScheme;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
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

        // Five sign-in attempts a minute for each email address from each network address.
        RateLimiter::for('login', fn (Request $request) => Limit::perMinute(5)
            ->by($request->string('email')->lower()->value().'|'.$request->ip()));
    }
}
