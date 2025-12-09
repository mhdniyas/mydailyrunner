@extends('layouts.mobile')

@section('title', $product['title'])
@section('header')
<div class="flex items-center">
    <button onclick="history.back()" class="mr-3 p-1">
        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/>
        </svg>
    </button>
    <span>{{ $product['title'] }}</span>
</div>
@endsection

@section('content')
<div>
    <!-- Product Images -->
    <div class="bg-white">
        <div class="swiper-container">
            <div class="flex overflow-x-auto snap-x snap-mandatory">
                @foreach($product['images'] as $image)
                <img src="{{ $image }}" alt="{{ $product['title'] }}" class="w-full h-80 object-cover flex-shrink-0 snap-start">
                @endforeach
            </div>
        </div>
    </div>

    <!-- Product Info -->
    <div class="bg-white p-4 mt-2">
        <h1 class="text-xl font-bold text-gray-900 mb-2">{{ $product['title'] }}</h1>
        <p class="text-2xl font-bold text-blue-600 mb-3">${{ number_format($product['price'], 2) }}</p>
        
        <div class="flex items-center mb-4">
            <span class="text-sm text-gray-500">Sold by</span>
            <span class="ml-2 text-sm font-medium text-gray-900">{{ $product['seller'] }}</span>
            <span class="ml-auto text-sm text-green-600">{{ $product['stock'] }} in stock</span>
        </div>

        <p class="text-gray-700 mb-6">{{ $product['description'] }}</p>
    </div>
</div>

<!-- Sticky Buy Button -->
<div class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 p-4">
    <div class="flex space-x-3">
        <button class="flex-1 bg-gray-200 text-gray-800 py-3 rounded-lg font-medium">
            Add to Cart
        </button>
        <button class="flex-1 bg-blue-600 text-white py-3 rounded-lg font-medium">
            Buy Now
        </button>
    </div>
</div>
@endsection