import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/auth_provider.dart';
import 'product_list_screen.dart';
import 'sale_list_screen.dart';
import 'financial_entry_list_screen.dart';
import 'daily_sales_screen.dart';
import 'product_form_screen.dart';
import 'product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch dashboard data on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final dashboard = authProvider.dashboardData;
    final isLoading = authProvider.isDashboardLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () => authProvider.fetchDashboard(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(user),
            if (isLoading && dashboard == null)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (dashboard == null)
              const SliverFillRemaining(
                child: Center(child: Text("Unable to load dashboard")),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCards(dashboard['summary']),
                      const SizedBox(height: 24),
                      _buildSectionHeader(context, "Product Inventory", Icons.inventory_2_rounded, Colors.blue),
                      const SizedBox(height: 16),
                      _buildProductInventory(dashboard['inventory']),
                      const SizedBox(height: 24),
                      _buildSectionHeader(context, "Recent Activities", Icons.history_rounded, Colors.purple),
                      const SizedBox(height: 16),
                      _buildAlertSection(
                        "Low Stock Alerts (${dashboard['low_stock'].length})",
                        Icons.warning_amber_rounded,
                        Colors.redAccent,
                        details: dashboard['low_stock'],
                      ),
                      _buildAlertSection(
                        "Recent Sales (${dashboard['recent_sales'].length})",
                        Icons.receipt_long_rounded,
                        Colors.green,
                        details: dashboard['recent_sales'],
                      ),
                      _buildAlertSection(
                        "Pending Payments (${dashboard['pending_payments'].length})",
                        Icons.payment_rounded,
                        Colors.orange,
                        details: dashboard['pending_payments'],
                      ),
                      const SizedBox(height: 140),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(Map<String, dynamic>? user) {
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.blue.shade900,
      leading: IconButton(
        icon: const Icon(Icons.menu_rounded, color: Colors.white),
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade900, Colors.indigo.shade800],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    child: Text(
                      user?['name']?[0] ?? 'U',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Dashboard", style: TextStyle(color: Colors.white70, fontSize: 14)),
                        Text(
                          user?['name'] ?? 'User',
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> summary) {
    double stockValue = double.tryParse(summary['total_stock_value'].toString()) ?? 0.0;
    double todaySales = double.tryParse(summary['today_sales'].toString()) ?? 0.0;
    double cashIn = double.tryParse(summary['cash_in'].toString()) ?? 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                "Total Stock",
                "₹${stockValue.toStringAsFixed(0)}",
                Icons.inventory_2_rounded,
                [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
                "Current Inventory",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductListScreen())),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                "Today Sales",
                "₹${todaySales.toStringAsFixed(0)}",
                Icons.receipt_long_rounded,
                [const Color(0xFF10B981), const Color(0xFF059669)],
                "Gross Revenue",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SaleListScreen())),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                "CASH IN",
                "₹${cashIn.toStringAsFixed(0)}",
                Icons.account_balance_wallet_rounded,
                [const Color(0xFFF59E0B), const Color(0xFFD97706)],
                "Monthly Flow",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FinancialEntryListScreen())),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                "Daily WORK",
                summary['workflow_status'] ?? 'Active',
                Icons.task_alt_rounded,
                [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)],
                "Current Status",
                isAction: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, List<Color> colors, String subtitle, {bool isAction = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: colors[0].withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: colors[0], size: 14),
            ),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 9, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(isAction ? Icons.play_arrow_rounded : Icons.trending_up_rounded, size: 8, color: colors[0]),
                const SizedBox(width: 2),
                Expanded(child: Text(subtitle, style: TextStyle(fontSize: 7, color: colors[0], fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        TextButton(
          onPressed: () {
            if (title == "Product Inventory") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductListScreen()),
              );
            }
          },
          child: Text("View All", style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildProductInventory(List<dynamic> products) {
    if (products.isEmpty) {
      return Container(
        height: 100,
        alignment: Alignment.center,
        child: const Text("No products found", style: TextStyle(color: Colors.grey)),
      );
    }
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          
          double currentStock = 0.0;
          if (product['current_stock'] != null) {
            currentStock = double.tryParse(product['current_stock'].toString()) ?? 0.0;
          }
          
          double minStock = 0.0;
          if (product['min_stock_level'] != null) {
            minStock = double.tryParse(product['min_stock_level'].toString()) ?? 0.0;
          }

          return _buildInventoryCard(
            product['short_name'] ?? product['name'] ?? 'Unknown',
            product['unit'] ?? '',
            currentStock,
            minStock,
            lastDiscrepancy: product['last_discrepancy'],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: product)),
            ),
          );
        },
      ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.1),
    );
  }

  Widget _buildInventoryCard(String name, String unit, double stock, double min, {Map<String, dynamic>? lastDiscrepancy, VoidCallback? onTap}) {
    bool isLow = stock <= min;
    bool isOutOfStock = stock <= 0;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: isOutOfStock 
                ? Colors.red.withOpacity(0.2) 
                : isLow 
                    ? Colors.orange.withOpacity(0.2) 
                    : Colors.grey.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Subtle background accent
              Positioned(
                right: -10,
                top: -10,
                child: Icon(
                  Icons.inventory_2_rounded,
                  size: 60,
                  color: (isOutOfStock ? Colors.red : isLow ? Colors.orange : Colors.blue).withOpacity(0.03),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: (isOutOfStock ? Colors.red : isLow ? Colors.orange : Colors.blue).shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isOutOfStock ? Icons.error_outline_rounded : isLow ? Icons.warning_amber_rounded : Icons.inventory_2_outlined,
                            size: 14,
                            color: isOutOfStock ? Colors.red : isLow ? Colors.orange.shade700 : Colors.blue.shade700,
                          ),
                        ),
                        _buildStockBadge(isOutOfStock, isLow),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: -0.2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (lastDiscrepancy != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        "Last Discrepancy:",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 7, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        lastDiscrepancy['date'],
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 7),
                      ),
                      Text(
                        "${(double.tryParse(lastDiscrepancy['amount']?.toString() ?? '0') ?? 0) >= 0 ? '+' : ''}${lastDiscrepancy['amount']} $unit",
                        style: TextStyle(
                          color: (double.tryParse(lastDiscrepancy['amount']?.toString() ?? '0') ?? 0) >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else ...[
                      Text(
                        unit,
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 8, fontWeight: FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "STOCK",
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 7, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                            Text(
                              stock.toInt().toString(),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: isOutOfStock ? Colors.red : isLow ? Colors.orange.shade800 : Colors.blue.shade900,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isOutOfStock ? Colors.red.shade50 : isLow ? Colors.orange.shade50 : Colors.blue.shade50,
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 6,
                            color: isOutOfStock ? Colors.red : isLow ? Colors.orange : Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockBadge(bool isOut, bool isLow) {
    final Color color = isOut ? Colors.red : isLow ? Colors.orange : Colors.green;
    final String text = isOut ? "OUT" : isLow ? "LOW" : "OK";
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color.withOpacity(0.9),
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildAlertSection(String title, IconData icon, Color color, {List<dynamic>? details}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        trailing: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        children: [
          if (details == null || details.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text("No items to display", style: TextStyle(fontSize: 12, color: Colors.grey)))
          else
            ...details.map((item) => ListTile(
                  dense: true,
                  onTap: () {
                    if (title.contains("Low Stock")) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(product: item)));
                    } else if (title.contains("Recent Sales")) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SaleListScreen()));
                    } else if (title.contains("Pending Payments")) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const FinancialEntryListScreen()));
                    }
                  },
                  title: Text(item['short_name'] ?? item['name'] ?? item['customer']?['name'] ?? "Unknown", style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                  subtitle: Text(item['current_stock'] != null ? "Stock: ${item['current_stock']}" : "Amount: ₹${item['total_amount'] ?? item['due_amount']}", style: const TextStyle(fontSize: 10)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 8, color: Colors.grey),
                )),
        ],
      ),
    );
  }
}
