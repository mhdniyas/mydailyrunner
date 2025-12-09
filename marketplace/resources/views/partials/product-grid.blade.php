<!-- Premium Products Grid -->
<section class="px-4 pb-6">
    <div class="flex items-center justify-between mb-5">
        <div>
            <h2 class="text-xl font-bold text-gray-900">Featured Products</h2>
            <p class="text-sm text-gray-500 mt-1">Handpicked cricket essentials</p>
        </div>
        <button class="flex items-center text-orange-600 font-medium text-sm">
            <span>View All</span>
            <svg class="w-4 h-4 ml-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"/>
            </svg>
        </button>
    </div>
    <div class="grid grid-cols-2 gap-4">
        @foreach($products as $product)
        <div class="group bg-white rounded-2xl shadow-sm overflow-hidden border border-gray-100 hover:shadow-lg hover:border-orange-200 transition-all duration-300" data-product-id="{{ $product['id'] }}">
            <div class="relative overflow-hidden">
                <img src="{{ $product['image'] }}" alt="{{ $product['title'] }}" class="w-full h-36 object-cover group-hover:scale-105 transition-transform duration-300">
                @if($product['discount'])
                <span class="absolute top-3 left-3 bg-red-500 text-white text-xs px-2 py-1 rounded-full font-semibold">-{{ $product['discount'] }}%</span>
                @endif
                @if($product['prime'])
                <span class="absolute top-3 left-3 mt-8 bg-blue-600 text-white text-xs px-2 py-1 rounded-full font-semibold">Prime</span>
                @endif
                <button class="wishlist-btn absolute top-3 right-3 bg-white/90 backdrop-blur-sm rounded-full p-2 shadow-lg hover:bg-white transition-all duration-200" data-product-id="{{ $product['id'] }}">
                    <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"/>
                    </svg>
                </button>
            </div>
            <div class="p-4">
                <h3 class="font-semibold text-gray-900 text-sm mb-2 line-clamp-2 group-hover:text-orange-600 transition-colors">{{ $product['title'] }}</h3>
                
                <!-- Rating -->
                <div class="flex items-center mb-2">
                    <div class="flex text-yellow-400">
                        @for($i = 1; $i <= 5; $i++)
                            @if($i <= floor($product['rating']))
                                <svg class="w-3 h-3 fill-current" viewBox="0 0 20 20">
                                    <path d="M10 15l-5.878 3.09 1.123-6.545L.489 6.91l6.572-.955L10 0l2.939 5.955 6.572.955-4.756 4.635 1.123 6.545z"/>
                                </svg>
                            @else
                                <svg class="w-3 h-3 text-gray-300 fill-current" viewBox="0 0 20 20">
                                    <path d="M10 15l-5.878 3.09 1.123-6.545L.489 6.91l6.572-.955L10 0l2.939 5.955 6.572.955-4.756 4.635 1.123 6.545z"/>
                                </svg>
                            @endif
                        @endfor
                    </div>
                    <span class="text-xs text-gray-500 ml-1">({{ $product['reviews'] }})</span>
                </div>

                <!-- Price -->
                <div class="mb-3">
                    <span class="text-lg font-bold text-gray-900">${{ number_format($product['price'], 2) }}</span>
                    @if($product['original_price'] > $product['price'])
                    <span class="text-sm text-gray-500 line-through ml-1">${{ number_format($product['original_price'], 2) }}</span>
                    @endif
                </div>

                <p class="text-xs text-gray-500 mb-3">by {{ $product['seller'] }}</p>
                
                <button class="add-to-cart-btn w-full bg-gradient-to-r from-orange-500 to-orange-600 hover:from-orange-600 hover:to-orange-700 text-white py-2.5 rounded-xl text-sm font-semibold shadow-md hover:shadow-lg transform hover:scale-[1.02] active:scale-[0.98] transition-all duration-200" 
                        data-product-id="{{ $product['id'] }}"
                        data-title="{{ $product['title'] }}"
                        data-price="{{ $product['price'] }}"
                        data-image="{{ $product['image'] }}">
                    Add to Cart
                </button>
            </div>
        </div>
        @endforeach
    </div>
</section>