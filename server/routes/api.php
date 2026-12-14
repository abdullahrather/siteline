<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ChecklistItemController;
use App\Http\Controllers\Api\CompanyController;
use App\Http\Controllers\Api\CustomerController;
use App\Http\Controllers\Api\InvoiceController;
use App\Http\Controllers\Api\InvoiceEInvoiceController;
use App\Http\Controllers\Api\InvoicePdfController;
use App\Http\Controllers\Api\JobDictationController;
use App\Http\Controllers\Api\JobInvoiceController;
use App\Http\Controllers\Api\JobPhotoController;
use App\Http\Controllers\Api\JobReportController;
use App\Http\Controllers\Api\JobSignatureController;
use App\Http\Controllers\Api\JobStatusController;
use App\Http\Controllers\Api\JobWorkNotesController;
use App\Http\Controllers\Api\LiveController;
use App\Http\Controllers\Api\MaterialController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PushTokenController;
use App\Http\Controllers\Api\QuoteController;
use App\Http\Controllers\Api\QuotePdfController;
use App\Http\Controllers\Api\SiteController;
use App\Http\Controllers\Api\SyncController;
use App\Http\Controllers\Api\TeamController;
use App\Http\Controllers\Api\TimeEntryController;
use App\Http\Controllers\Api\WorkOrderController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:login');

Route::middleware(['auth:sanctum', 'throttle:api'])->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/team', [TeamController::class, 'index']);
    Route::get('/company', [CompanyController::class, 'show']);
    Route::put('/company', [CompanyController::class, 'update']);

    Route::apiResource('customers', CustomerController::class);
    Route::post('/customers/{customer}/sites', [SiteController::class, 'store']);
    Route::apiResource('sites', SiteController::class)->only(['update', 'destroy']);

    Route::apiResource('jobs', WorkOrderController::class)->parameters(['jobs' => 'job']);
    Route::post('/jobs/{job}/status', JobStatusController::class);
    Route::put('/jobs/{job}/work-notes', JobWorkNotesController::class);
    Route::post('/jobs/{job}/dictation', JobDictationController::class)->middleware('throttle:dictation');
    Route::get('/jobs/{job}/report', JobReportController::class);
    Route::post('/jobs/{job}/photos', [JobPhotoController::class, 'store']);
    Route::apiResource('photos', JobPhotoController::class)->only(['show', 'destroy']);
    Route::post('/jobs/{job}/signature', [JobSignatureController::class, 'store']);
    Route::get('/jobs/{job}/signature', [JobSignatureController::class, 'show']);
    Route::post('/checklist-items/{item}/check', ChecklistItemController::class);
    Route::apiResource('time-entries', TimeEntryController::class)->only(['update', 'destroy'])
        ->parameters(['time-entries' => 'entry']);
    Route::apiResource('materials', MaterialController::class)->only(['update', 'destroy'])
        ->whereUuid('material');
    Route::get('/sync', SyncController::class);

    Route::apiResource('quotes', QuoteController::class);
    Route::post('/quotes/{quote}/send', [QuoteController::class, 'send']);
    Route::post('/quotes/{quote}/accept', [QuoteController::class, 'accept']);
    Route::post('/quotes/{quote}/decline', [QuoteController::class, 'decline']);
    Route::post('/quotes/{quote}/reopen', [QuoteController::class, 'reopen']);
    Route::get('/quotes/{quote}/pdf', QuotePdfController::class);

    Route::post('/jobs/{job}/invoice', JobInvoiceController::class);
    Route::apiResource('invoices', InvoiceController::class)->only(['index', 'show', 'update', 'destroy']);
    Route::post('/invoices/{invoice}/issue', [InvoiceController::class, 'issue']);
    Route::put('/invoices/{invoice}/payment', [InvoiceController::class, 'payment']);
    Route::post('/invoices/{invoice}/cancel', [InvoiceController::class, 'cancel']);
    Route::get('/invoices/{invoice}/pdf', InvoicePdfController::class);
    Route::get('/invoices/{invoice}/e-invoice', InvoiceEInvoiceController::class);

    Route::get('/live', LiveController::class);
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::post('/notifications/read', [NotificationController::class, 'readAll']);
    Route::post('/notifications/{notification}/read', [NotificationController::class, 'read'])->whereUuid('notification');
    Route::post('/push-tokens', [PushTokenController::class, 'store']);
});
