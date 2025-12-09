<?php

use Illuminate\Support\Facades\Route;

use App\Http\Controllers\EntryController;

Route::get('/', [EntryController::class, 'index']);
Route::post('/entry', [EntryController::class, 'store'])->name('entry.store');

Route::get('/guidance', [EntryController::class, 'guidance'])->name('guidance');

use App\Http\Controllers\ChatController;
Route::get('/chat', [ChatController::class, 'index'])->name('chat');
Route::post('/chat/send', [ChatController::class, 'send'])->name('chat.send');
Route::get('/status', [ChatController::class, 'status'])->name('status');
