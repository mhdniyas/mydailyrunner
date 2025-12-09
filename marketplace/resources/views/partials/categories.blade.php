<!-- Professional Categories Section -->
<section class="bg-gradient-to-r from-gray-50 to-white shadow-sm">
    <div class="px-4 py-5">
        <div class="flex items-center justify-between mb-4">
            <h2 class="text-lg font-bold text-gray-900">Shop by Category</h2>
            <button class="text-sm text-orange-600 font-medium">View All</button>
        </div>
        <div class="grid grid-cols-3 gap-4">
            @foreach($categories as $category)
            <div class="group bg-white rounded-xl p-4 shadow-sm border border-gray-100 hover:shadow-md transition-all duration-200 active:scale-95">
                <div class="w-12 h-12 bg-gradient-to-br from-orange-100 to-orange-50 rounded-xl flex items-center justify-center mb-3 mx-auto group-hover:from-orange-200 group-hover:to-orange-100 transition-colors">
                    <svg class="w-6 h-6 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24" stroke-width="2">
                        @if($category['icon'] === 'zap')
                            <path stroke-linecap="round" stroke-linejoin="round" d="M13 10V3L4 14h7v7l9-11h-7z"/>
                        @elseif($category['icon'] === 'circle')
                            <circle cx="12" cy="12" r="10"/>
                        @elseif($category['icon'] === 'shield')
                            <path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/>
                        @elseif($category['icon'] === 'shirt')
                            <path stroke-linecap="round" stroke-linejoin="round" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                        @elseif($category['icon'] === 'target')
                            <circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/>
                        @elseif($category['icon'] === 'activity')
                            <polyline points="22,12 18,12 15,21 9,3 6,12 2,12"/>
                        @endif
                    </svg>
                </div>
                <h3 class="text-sm font-semibold text-gray-900 text-center group-hover:text-orange-600 transition-colors">{{ $category['name'] }}</h3>
            </div>
            @endforeach
        </div>
    </div>
</section>