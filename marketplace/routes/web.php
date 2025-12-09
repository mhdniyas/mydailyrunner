<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\MarketplaceController;

Route::get('/', [MarketplaceController::class, 'index'])->name('marketplace.index');
Route::get('/search', [MarketplaceController::class, 'search'])->name('marketplace.search');
Route::get('/categories', [MarketplaceController::class, 'categories'])->name('marketplace.categories');
Route::get('/deals', [MarketplaceController::class, 'deals'])->name('marketplace.deals');
Route::get('/cart', [MarketplaceController::class, 'cart'])->name('marketplace.cart');
Route::get('/wishlist', [MarketplaceController::class, 'wishlist'])->name('marketplace.wishlist');
