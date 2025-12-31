<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Sale;
use App\Models\Product;
use App\Models\DailyStockCheck;
use App\Models\StockIn;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class DailySalesController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $shopId = $request->input('shop_id');

        if (!$shopId) {
            $shopUser = \App\Models\ShopUser::where('user_id', $user->id)->first();
            $shopId = $shopUser ? $shopUser->shop_id : null;
        }

        if (!$shopId) {
            return response()->json(['message' => 'No shop found.'], 404);
        }

        $dateStr = $request->input('date', Carbon::today()->toDateString());
        $date = Carbon::parse($dateStr);
        
        // Get all sales for the date
        $sales = Sale::where('shop_id', $shopId)
            ->whereDate('sale_date', $date)
            ->with(['items.product.category'])
            ->get();

        // Get morning stock checks
        $morningStockChecks = DailyStockCheck::where('shop_id', $shopId)
            ->whereDate('created_at', $date)
            ->where('check_type', 'morning')
            ->get()
            ->keyBy('product_id');

        // Get evening stock checks
        $eveningStockChecks = DailyStockCheck::where('shop_id', $shopId)
            ->whereDate('created_at', $date)
            ->where('check_type', 'evening')
            ->get()
            ->keyBy('product_id');

        // Get bag averages from the most recent stock in
        $bagAverages = DB::table('stock_ins')
            ->select('product_id', DB::raw('MAX(id) as latest_id'))
            ->where('shop_id', $shopId)
            ->where('bags', '>', 0)
            ->groupBy('product_id');
            
        $latestStockIns = StockIn::joinSub($bagAverages, 'latest_stock_ins', function($join) {
                $join->on('stock_ins.id', '=', 'latest_stock_ins.latest_id');
            })
            ->get()
            ->keyBy('product_id');

        // Calculate totals by category
        $categoryTotals = [];
        $productSales = [];
        
        foreach ($sales as $sale) {
            foreach ($sale->items as $item) {
                $productId = $item->product_id;
                
                if (!isset($productSales[$productId])) {
                    $productSales[$productId] = [
                        'product' => $item->product,
                        'quantity' => 0,
                        'amount' => 0
                    ];
                }
                
                $productSales[$productId]['quantity'] += $item->quantity;
                $productSales[$productId]['amount'] += $item->subtotal;
            }
        }
        
        $totalDayAmount = $sales->sum('total_amount');

        foreach ($productSales as $productId => $productData) {
            $product = $productData['product'];
            $categoryId = $product->category->id;
            $categoryName = $product->category->name;
            
            if (!isset($categoryTotals[$categoryId])) {
                $categoryTotals[$categoryId] = [
                    'id' => $categoryId,
                    'name' => $categoryName,
                    'quantity' => 0,
                    'amount' => 0,
                    'products' => []
                ];
            }
            
            $categoryTotals[$categoryId]['quantity'] += $productData['quantity'];
            $categoryTotals[$categoryId]['amount'] += $productData['amount'];
            
            $morningStock = $morningStockChecks->get($productId);
            $eveningStock = $eveningStockChecks->get($productId);
            $stockIn = $latestStockIns->get($productId);
            $bagAverage = $stockIn ? $stockIn->getActualBagWeight() : null;
            
            $categoryTotals[$categoryId]['products'][] = [
                'id' => $productId,
                'name' => $product->name,
                'short_name' => $product->short_name,
                'malayalam_name' => $product->malayalam_name,
                'quantity' => $productData['quantity'],
                'amount' => $productData['amount'],
                'unit' => $product->unit,
                'current_stock' => $product->current_stock,
                'sale_percentage' => $totalDayAmount > 0 ? ($productData['amount'] / $totalDayAmount) * 100 : 0,
                'morning_stock' => $morningStock ? $morningStock->physical_stock : null,
                'evening_stock' => $eveningStock ? $eveningStock->physical_stock : null,
                'system_stock' => $eveningStock ? $eveningStock->system_stock : ($morningStock ? $morningStock->system_stock : null),
                'morning_discrepancy' => $morningStock ? $morningStock->discrepancy : null,
                'evening_discrepancy' => $eveningStock ? $eveningStock->discrepancy : null,
                'bag_average' => $bagAverage,
                'calculated_bags' => $bagAverage && $bagAverage > 0 ? 
                    round($productData['quantity'] / $bagAverage, 1) : null
            ];
        }

        // Calculate Balances
        $totalSalesIncome = DB::table('sales')->where('shop_id', $shopId)->sum('paid_amount');
        $totalOtherIncome = DB::table('financial_entries')->where('shop_id', $shopId)->where('type', 'income')->sum('amount');
        $totalExpenses = DB::table('financial_entries')->where('shop_id', $shopId)->where('type', 'expense')->sum('amount');
        $shopWalletBalance = ($totalSalesIncome + $totalOtherIncome) - $totalExpenses;

        // Fetch all products for stock summary
        $allShopProducts = Product::where('shop_id', $shopId)->orderBy('name')->get(['id', 'name', 'malayalam_name', 'short_name', 'current_stock', 'unit']);

        return response()->json([
            'summary' => [
                'total_sales' => $sales->count(),
                'total_amount' => $sales->sum('total_amount'),
                'total_paid' => $sales->sum('paid_amount'),
                'total_due' => $sales->sum('due_amount'),
                'system_balance' => $shopWalletBalance,
                'shop_balance' => $sales->where('sale_date', $date->toDateString())->sum('paid_amount'),
                'stock_balances' => $allShopProducts
            ],
            'categories' => array_values($categoryTotals),
            'date' => $date->toDateString()
        ]);
    }
}
