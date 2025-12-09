<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class MarketplaceController extends Controller
{
    public function index()
    {
        // Cricket marketplace products
        $products = [
            [
                'id' => 1,
                'title' => 'Professional Cricket Bat - English Willow',
                'price' => 299.99,
                'original_price' => 399.99,
                'image' => 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=400',
                'rating' => 4.5,
                'reviews' => 234,
                'seller' => 'CricketPro',
                'prime' => true,
                'discount' => 25
            ],
            [
                'id' => 2,
                'title' => 'Cricket Helmet - Professional Grade',
                'price' => 89.99,
                'original_price' => 119.99,
                'image' => 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=400',
                'rating' => 4.3,
                'reviews' => 156,
                'seller' => 'SafePlay Sports',
                'prime' => true,
                'discount' => 25
            ],
            [
                'id' => 3,
                'title' => 'Cricket Ball Set - Leather (Pack of 6)',
                'price' => 45.99,
                'original_price' => 59.99,
                'image' => 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=400',
                'rating' => 4.7,
                'reviews' => 89,
                'seller' => 'SportsMart',
                'prime' => false,
                'discount' => 23
            ],
            [
                'id' => 4,
                'title' => 'Cricket Pads - Lightweight Protection',
                'price' => 129.99,
                'original_price' => 169.99,
                'image' => 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=400',
                'rating' => 4.4,
                'reviews' => 67,
                'seller' => 'GuardianGear',
                'prime' => true,
                'discount' => 24
            ],
            [
                'id' => 5,
                'title' => 'Cricket Gloves - Premium Leather',
                'price' => 79.99,
                'original_price' => 99.99,
                'image' => 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=400',
                'rating' => 4.6,
                'reviews' => 123,
                'seller' => 'HandProtect',
                'prime' => true,
                'discount' => 20
            ],
            [
                'id' => 6,
                'title' => 'Cricket Stumps Set - Wooden',
                'price' => 34.99,
                'original_price' => 44.99,
                'image' => 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=400',
                'rating' => 4.2,
                'reviews' => 45,
                'seller' => 'FieldMaster',
                'prime' => false,
                'discount' => 22
            ]
        ];

        $categories = [
            ['name' => 'Bats', 'icon' => 'zap'],
            ['name' => 'Balls', 'icon' => 'circle'],
            ['name' => 'Protective Gear', 'icon' => 'shield'],
            ['name' => 'Clothing', 'icon' => 'shirt'],
            ['name' => 'Accessories', 'icon' => 'target'],
            ['name' => 'Training', 'icon' => 'activity']
        ];

        return view('marketplace.index', compact('products', 'categories'));
    }

    public function search(Request $request)
    {
        $query = $request->get('q', '');
        // Mock search results
        $products = [
            [
                'id' => 1,
                'title' => 'Professional Cricket Bat - English Willow',
                'price' => 299.99,
                'image' => 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=400',
                'rating' => 4.5,
                'reviews' => 234,
                'seller' => 'CricketPro'
            ]
        ];
        
        return response()->json($products);
    }

    public function categories()
    {
        return view('marketplace.categories');
    }

    public function deals()
    {
        return view('marketplace.deals');
    }

    public function cart()
    {
        return view('marketplace.cart');
    }

    public function wishlist()
    {
        return view('marketplace.wishlist');
    }


}