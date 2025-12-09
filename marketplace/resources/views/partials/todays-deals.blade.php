<!-- Premium Today's Deals Section -->
<section class="mx-4 mb-6">
    <div class="bg-white rounded-2xl p-5 shadow-sm border border-gray-100">
        <div class="flex items-center justify-between mb-4">
            <div class="flex items-center">
                <div class="w-8 h-8 bg-gradient-to-br from-red-500 to-pink-600 rounded-lg flex items-center justify-center mr-3">
                    <svg class="w-4 h-4 text-white" fill="currentColor" viewBox="0 0 20 20">
                        <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                    </svg>
                </div>
                <div>
                    <h2 class="text-lg font-bold text-gray-900">Today's Deals</h2>
                    <p class="text-xs text-gray-500">Limited time offers</p>
                </div>
            </div>
            <span class="bg-red-100 text-red-600 text-xs px-2 py-1 rounded-full font-semibold">24h left</span>
        </div>
        <div class="flex space-x-4 overflow-x-auto pb-2">
            @foreach(array_slice($products, 0, 3) as $product)
            <div class="group flex-shrink-0 w-36 bg-gray-50 rounded-xl p-3 hover:bg-gray-100 transition-colors">
                <div class="relative mb-3">
                    <img src="{{ $product['image'] }}" alt="{{ $product['title'] }}" class="w-full h-20 object-cover rounded-lg group-hover:scale-105 transition-transform duration-200">
                    <div class="absolute -top-1 -right-1 bg-red-500 text-white text-xs px-1.5 py-0.5 rounded-full font-bold">-{{ $product['discount'] }}%</div>
                </div>
                <h3 class="text-xs font-medium text-gray-900 mb-1 line-clamp-2">{{ $product['title'] }}</h3>
                <div class="flex items-center justify-between">
                    <div>
                        <p class="text-sm font-bold text-red-600">${{ number_format($product['price'], 2) }}</p>
                        <p class="text-xs text-gray-400 line-through">${{ number_format($product['original_price'], 2) }}</p>
                    </div>
                    <button class="bg-orange-500 text-white p-1.5 rounded-lg hover:bg-orange-600 transition-colors">
                        <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"/>
                        </svg>
                    </button>
                </div>
            </div>
            @endforeach
        </div>
    </div>
</section>