import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../providers/daily_sales_provider.dart';
import 'sale_create_screen.dart';
import 'daily_stock_check_screen.dart';

class DailySalesScreen extends StatefulWidget {
  const DailySalesScreen({super.key});

  @override
  State<DailySalesScreen> createState() => _DailySalesScreenState();
}

class _DailySalesScreenState extends State<DailySalesScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DailySalesProvider>(context, listen: false).fetchDailySales(
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DailySalesProvider>(context);
    final data = provider.dailySalesData;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: const Text("Daily Sales", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: provider.isLoading && data == null
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(provider),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadData();
    }
  }

  Widget _buildBody(DailySalesProvider provider) {
    if (provider.error != null) {
      return Center(child: Text("Error: ${provider.error}"));
    }

    final data = provider.dailySalesData;
    if (data == null) return const SizedBox();

    final summary = data['summary'] as Map<String, dynamic>;
    final categories = data['categories'] as List<dynamic>;
    final stockBalances = summary['stock_balances'] as List<dynamic>? ?? [];
    
    // Aggregate all products from all categories
    final List<dynamic> allProducts = [];
    for (var cat in categories) {
      if (cat['products'] != null) {
        allProducts.addAll(cat['products']);
      }
    }

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
        child: Column(
          children: [
            _buildDateBanner(),
            const SizedBox(height: 24),
            _buildStockSummarySection(stockBalances),
            const SizedBox(height: 24),
            _buildQuickActions(context),
            const SizedBox(height: 24),
            if (allProducts.isNotEmpty)
              _buildProductBreakdownCard(allProducts)
            else
              _buildEmptyState(),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildDateBanner() {
    return FadeInDown(
      duration: const Duration(milliseconds: 400),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.blue.shade900,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.2), blurRadius: 10)],
        ),
        child: Row(
          children: [
            const Icon(Icons.event_note_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockSummarySection(List<dynamic> stockBalances) {
    if (stockBalances.isEmpty) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            "System Stock Balance",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey),
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: stockBalances.length,
            clipBehavior: Clip.none,
            itemBuilder: (context, index) {
              final item = stockBalances[index];
              return _buildStockCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStockCard(dynamic item) {
    final String malayalamName = item['malayalam_name'] ?? item['name'] ?? '??';
    final String value = "${item['current_stock']} ${item['unit'] ?? ''}";
    final double stockValue = _parseNum(item['current_stock']);
    final bool isLow = stockValue < 10; // Simple low stock indicator

    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isLow ? Colors.orange.shade100 : Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            malayalamName,
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 11, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w900, 
              fontSize: 16, 
              color: isLow ? Colors.orange.shade700 : const Color(0xFF1E293B)
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildProductBreakdownCard(List<dynamic> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            "Sold Products Analysis",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
        ),
        ...products.map((product) => _buildSaleProductCard(product)).toList(),
      ],
    );
  }

  Widget _buildSaleProductCard(dynamic product) {
    final String malayalamName = product['malayalam_name'] ?? product['name'] ?? 'Unknown';
    final String shortName = product['short_name'] ?? (product['name'] != null ? product['name'].substring(0, 2) : '??');
    final double percentage = _parseNum(product['sale_percentage']);
    final double stock = _parseNum(product['current_stock']);
    final String unit = product['unit'] ?? '';

    return FadeInUp(
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    shortName,
                    style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        malayalamName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${product['quantity']} $unit Sold",
                        style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "₹${_parseNum(product['amount']).toStringAsFixed(0)}",
                    style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w900, fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildProductMetric("Current Stock", "${stock.toInt()} $unit"),
                  _buildProductMetric("Contribution", "${percentage.toStringAsFixed(1)}%", isAccent: true),
                  _buildProductMetric("Items Sold", "${product['quantity']}"),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductMetric(String label, String value, {bool isAccent = false}) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w900, 
            color: isAccent ? const Color(0xFF3B82F6) : const Color(0xFF1E293B), 
            fontSize: 14
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            "New Sale", 
            Icons.add_shopping_cart_rounded, 
            Colors.indigo,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SaleCreateScreen())),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            "Stock Check", 
            Icons.fact_check_rounded, 
            Colors.blue.shade700,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyStockCheckScreen())),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  double _parseNum(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.query_stats_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No sales activity recorded for this day", style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
