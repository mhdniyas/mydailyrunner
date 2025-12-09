@extends('layouts.mobile')

@section('title', 'Add Product')
@section('header', 'Add Product')

@section('content')
<div class="p-4">
    <form class="space-y-6">
        <!-- Step 1: Basic Details -->
        <div class="bg-white rounded-lg p-4">
            <h2 class="text-lg font-medium mb-4">Product Details</h2>
            
            <div class="space-y-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Product Title</label>
                    <input type="text" class="w-full p-3 border border-gray-300 rounded-lg" placeholder="Enter product name">
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Category</label>
                    <select class="w-full p-3 border border-gray-300 rounded-lg">
                        <option>Electronics</option>
                        <option>Fashion</option>
                        <option>Home & Garden</option>
                    </select>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Description</label>
                    <textarea class="w-full p-3 border border-gray-300 rounded-lg h-24" placeholder="Describe your product"></textarea>
                </div>
            </div>
        </div>

        <!-- Step 2: Pricing -->
        <div class="bg-white rounded-lg p-4">
            <h2 class="text-lg font-medium mb-4">Pricing & Stock</h2>
            
            <div class="grid grid-cols-2 gap-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Price ($)</label>
                    <input type="number" class="w-full p-3 border border-gray-300 rounded-lg" placeholder="0.00">
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Stock</label>
                    <input type="number" class="w-full p-3 border border-gray-300 rounded-lg" placeholder="0">
                </div>
            </div>
        </div>

        <!-- Step 3: Images -->
        <div class="bg-white rounded-lg p-4">
            <h2 class="text-lg font-medium mb-4">Product Images</h2>
            
            <div class="border-2 border-dashed border-gray-300 rounded-lg p-6 text-center">
                <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                    <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
                <p class="mt-2 text-sm text-gray-600">Tap to upload images</p>
                <input type="file" class="hidden" multiple accept="image/*">
            </div>
        </div>

        <!-- Submit Button -->
        <div class="sticky bottom-20 bg-white p-4 -mx-4">
            <button type="submit" class="w-full bg-green-600 text-white py-3 rounded-lg font-medium">
                Publish Product
            </button>
        </div>
    </form>
</div>
@endsection