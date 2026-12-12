<?php

namespace Tests;

use Closure;
use GuzzleHttp\Promise\PromiseInterface;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Support\Facades\Http;

abstract class TestCase extends BaseTestCase
{
    /** What the geocoder answers: a response, or a closure such as one that throws. Finds nothing by default. */
    public PromiseInterface|Closure|null $geocoderAnswer = null;

    protected function setUp(): void
    {
        parent::setUp();
        // Tests never reach real services, such as the geocoder.
        Http::preventStrayRequests();
        Http::fake(['*/search*' => fn () => $this->geocoderAnswer instanceof Closure
            ? ($this->geocoderAnswer)()
            : $this->geocoderAnswer ?? Http::response([])]);
    }
}
