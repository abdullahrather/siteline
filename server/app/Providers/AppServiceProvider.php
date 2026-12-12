<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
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
        // Five sign-in attempts a minute for each email address from each network address.
        RateLimiter::for('login', fn (Request $request) => Limit::perMinute(5)
            ->by($request->string('email')->lower()->value().'|'.$request->ip()));
    }
}
