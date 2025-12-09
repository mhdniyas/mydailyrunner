// CricketMart Mobile App JavaScript
document.addEventListener('DOMContentLoaded', function() {
    // Initialize app state
    let cart = JSON.parse(localStorage.getItem('cricketmart_cart')) || [];
    let wishlist = JSON.parse(localStorage.getItem('cricketmart_wishlist')) || [];
    
    updateCartBadge();
    updateWishlistBadge();

    // Touch-friendly interactions
    const buttons = document.querySelectorAll('button, .btn');
    buttons.forEach(button => {
        button.style.minHeight = '44px';
    });

    // Search functionality
    const searchInput = document.getElementById('search-input');
    if (searchInput) {
        searchInput.addEventListener('input', function(e) {
            const query = e.target.value.toLowerCase();
            const products = document.querySelectorAll('[data-product-id]');
            
            products.forEach(product => {
                const title = product.querySelector('h3').textContent.toLowerCase();
                if (title.includes(query) || query === '') {
                    product.style.display = 'block';
                } else {
                    product.style.display = 'none';
                }
            });
        });
    }

    // Add to Cart functionality
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('add-to-cart-btn')) {
            e.preventDefault();
            const productId = e.target.dataset.productId;
            const title = e.target.dataset.title;
            const price = parseFloat(e.target.dataset.price);
            const image = e.target.dataset.image;
            
            addToCart({ id: productId, title, price, image });
        }
    });

    // Wishlist functionality
    document.addEventListener('click', function(e) {
        if (e.target.closest('.wishlist-btn')) {
            e.preventDefault();
            const btn = e.target.closest('.wishlist-btn');
            const productId = btn.dataset.productId;
            const productCard = btn.closest('[data-product-id]');
            const title = productCard.querySelector('h3').textContent;
            const price = productCard.querySelector('.text-lg.font-bold').textContent;
            const image = productCard.querySelector('img').src;
            
            toggleWishlist({ id: productId, title, price, image }, btn);
        }
    });

    // Cart modal
    document.getElementById('cart-btn').addEventListener('click', function() {
        showCartModal();
    });

    document.getElementById('close-cart').addEventListener('click', function() {
        document.getElementById('cart-modal').classList.add('hidden');
    });

    // Wishlist modal
    document.getElementById('wishlist-btn').addEventListener('click', function() {
        showWishlistModal();
    });

    document.getElementById('close-wishlist').addEventListener('click', function() {
        document.getElementById('wishlist-modal').classList.add('hidden');
    });

    // Bottom navigation
    document.getElementById('categories-btn').addEventListener('click', function(e) {
        e.preventDefault();
        showToast('Categories feature coming soon!');
    });

    document.getElementById('deals-btn').addEventListener('click', function(e) {
        e.preventDefault();
        showToast('Deals page coming soon!');
    });

    document.getElementById('orders-btn').addEventListener('click', function(e) {
        e.preventDefault();
        showToast('Orders page coming soon!');
    });

    document.getElementById('account-btn').addEventListener('click', function(e) {
        e.preventDefault();
        showToast('Account page coming soon!');
    });

    // Functions
    function addToCart(product) {
        const existingItem = cart.find(item => item.id === product.id);
        
        if (existingItem) {
            existingItem.quantity += 1;
        } else {
            cart.push({ ...product, quantity: 1 });
        }
        
        localStorage.setItem('cricketmart_cart', JSON.stringify(cart));
        updateCartBadge();
        showToast(`${product.title} added to cart!`);
    }

    function toggleWishlist(product, btn) {
        const existingIndex = wishlist.findIndex(item => item.id === product.id);
        const heartIcon = btn.querySelector('svg');
        
        if (existingIndex > -1) {
            wishlist.splice(existingIndex, 1);
            heartIcon.classList.remove('text-red-500', 'fill-current');
            heartIcon.classList.add('text-gray-400');
            showToast('Removed from wishlist');
        } else {
            wishlist.push(product);
            heartIcon.classList.remove('text-gray-400');
            heartIcon.classList.add('text-red-500', 'fill-current');
            showToast('Added to wishlist!');
        }
        
        localStorage.setItem('cricketmart_wishlist', JSON.stringify(wishlist));
        updateWishlistBadge();
    }

    function updateCartBadge() {
        const badge = document.getElementById('cart-count');
        const totalItems = cart.reduce((sum, item) => sum + item.quantity, 0);
        badge.textContent = totalItems;
        badge.classList.toggle('hidden', totalItems === 0);
    }

    function updateWishlistBadge() {
        const badge = document.getElementById('wishlist-count');
        badge.textContent = wishlist.length;
        badge.classList.toggle('hidden', wishlist.length === 0);
    }

    function showCartModal() {
        const modal = document.getElementById('cart-modal');
        const itemsContainer = document.getElementById('cart-items');
        const totalContainer = document.getElementById('cart-total');
        const totalAmount = document.getElementById('total-amount');
        
        if (cart.length === 0) {
            itemsContainer.innerHTML = '<p class="text-gray-500 text-center py-8">Your cart is empty</p>';
            totalContainer.classList.add('hidden');
        } else {
            let total = 0;
            itemsContainer.innerHTML = cart.map(item => {
                total += item.price * item.quantity;
                return `
                    <div class="flex items-center space-x-3 p-2 border rounded">
                        <img src="${item.image}" alt="${item.title}" class="w-12 h-12 object-cover rounded">
                        <div class="flex-1">
                            <h4 class="text-sm font-medium">${item.title}</h4>
                            <p class="text-sm text-gray-500">$${item.price.toFixed(2)} x ${item.quantity}</p>
                        </div>
                        <button class="remove-item text-red-500" data-product-id="${item.id}">
                            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                            </svg>
                        </button>
                    </div>
                `;
            }).join('');
            
            totalAmount.textContent = total.toFixed(2);
            totalContainer.classList.remove('hidden');
        }
        
        modal.classList.remove('hidden');
    }

    function showWishlistModal() {
        const modal = document.getElementById('wishlist-modal');
        const itemsContainer = document.getElementById('wishlist-items');
        
        if (wishlist.length === 0) {
            itemsContainer.innerHTML = '<p class="text-gray-500 text-center py-8">Your wishlist is empty</p>';
        } else {
            itemsContainer.innerHTML = wishlist.map(item => `
                <div class="flex items-center space-x-3 p-2 border rounded">
                    <img src="${item.image}" alt="${item.title}" class="w-12 h-12 object-cover rounded">
                    <div class="flex-1">
                        <h4 class="text-sm font-medium">${item.title}</h4>
                        <p class="text-sm text-orange-600 font-semibold">${item.price}</p>
                    </div>
                    <button class="remove-wishlist text-red-500" data-product-id="${item.id}">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                        </svg>
                    </button>
                </div>
            `).join('');
        }
        
        modal.classList.remove('hidden');
    }

    function showToast(message) {
        const toast = document.createElement('div');
        toast.className = 'fixed top-20 left-4 right-4 bg-green-600 text-white p-3 rounded-lg z-50 transform transition-transform duration-300 translate-y-[-100px]';
        toast.textContent = message;
        document.body.appendChild(toast);
        
        setTimeout(() => toast.style.transform = 'translateY(0)', 100);
        setTimeout(() => {
            toast.style.transform = 'translateY(-100px)';
            setTimeout(() => document.body.removeChild(toast), 300);
        }, 2000);
    }

    // Remove item from cart
    document.addEventListener('click', function(e) {
        if (e.target.closest('.remove-item')) {
            const productId = e.target.closest('.remove-item').dataset.productId;
            cart = cart.filter(item => item.id !== productId);
            localStorage.setItem('cricketmart_cart', JSON.stringify(cart));
            updateCartBadge();
            showCartModal();
        }
    });

    // Remove item from wishlist
    document.addEventListener('click', function(e) {
        if (e.target.closest('.remove-wishlist')) {
            const productId = e.target.closest('.remove-wishlist').dataset.productId;
            wishlist = wishlist.filter(item => item.id !== productId);
            localStorage.setItem('cricketmart_wishlist', JSON.stringify(wishlist));
            updateWishlistBadge();
            showWishlistModal();
        }
    });
});