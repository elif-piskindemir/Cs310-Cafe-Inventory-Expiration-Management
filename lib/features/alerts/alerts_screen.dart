import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cafe_provider.dart';
import '../stock/stock_data.dart';
import '../inventory/product_info.dart';
import '../inventory/product_details_screen.dart';
import '../../services/alert_pref_service.dart';
import '../../services/product_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final ProductService _productService = ProductService();

  String selectedFilter = 'All';

  final List<String> filters = ['All', 'Expired', 'Expiring', 'Low Stock'];

  Stream<List<ProductInfo>>? _productsStream;
  String? _streamCafeId;

  Stream<List<ProductInfo>> getProductsStream(String cafeId) {
    if (_streamCafeId != cafeId) {
      _streamCafeId = cafeId;
      _productsStream = _productService.watchProducts(cafeId);
    }

    return _productsStream!;
  }

  @override
  void initState() {
    super.initState();
    loadSavedFilter();
  }

  Future<void> loadSavedFilter() async {
    try {
      final savedFilter = await AlertPreferencesService.loadFilter();

      if (!mounted) return;

      setState(() {
        selectedFilter = filters.contains(savedFilter) ? savedFilter : 'All';
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load saved filter')),
      );
    }
  }

  Future<void> changeFilter(String filter) async {
    setState(() {
      selectedFilter = filter;
    });

    try {
      await AlertPreferencesService.saveFilter(filter);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not save filter')));
    }
  }

  Future<void> openProduct(
    String productName,
    List<ProductInfo> products,
  ) async {
    final matches = products.where((p) => p.name == productName).toList();

    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product could not be found.')),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(product: matches.first),
      ),
    );

    if (mounted) setState(() {});
  }

  Widget buildAlertCard({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: TextStyle(color: color, fontWeight: FontWeight.w500),
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final cafeId = context.watch<CafeProvider>().activeCafeId;

    if (cafeId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Alerts')),
        body: const Center(child: Text('Please select a cafe first.')),
      );
    }

    if (stock.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Alerts')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(stock.error!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: stock.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (stock.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Alerts')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<List<ProductInfo>>(
      stream: getProductsStream(cafeId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Alerts')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 12),
                  const Text('Could not load products.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _productsStream = _productService.watchProducts(cafeId);
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Alerts')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final products = snapshot.data ?? [];
        final expiredCount = stock.batches
            .where((b) => b.quantity > 0 && b.isExpired)
            .length;

        final expiringCount = stock.batches
            .where(
              (b) =>
                  b.quantity > 0 &&
                  !b.isExpired &&
                  b.daysLeft >= 0 &&
                  b.daysLeft <= 2,
            )
            .length;

        final lowStockCount = products
            .where((p) => stock.availableQuantity(p.name) < p.minimumStock)
            .length;

        final totalAlerts = expiredCount + expiringCount + lowStockCount;

        final alertCounts = <String, int>{
          'All': totalAlerts,
          'Expired': expiredCount,
          'Expiring': expiringCount,
          'Low Stock': lowStockCount,
        };

        final batches = stock.batches.where((b) {
          if (b.quantity <= 0) return false;

          if (selectedFilter == 'Expired') {
            return b.isExpired;
          }

          if (selectedFilter == 'Expiring') {
            return !b.isExpired && b.daysLeft >= 0 && b.daysLeft <= 2;
          }

          if (selectedFilter == 'Low Stock') {
            return false;
          }

          return b.isExpired || b.daysLeft <= 2;
        }).toList();

        final lowStock = products.where((p) {
          if (selectedFilter != 'All' && selectedFilter != 'Low Stock') {
            return false;
          }

          return stock.availableQuantity(p.name) < p.minimumStock;
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Alerts')),
          body: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: totalAlerts == 0
                          ? [Colors.green.shade800, Colors.green.shade500]
                          : const [Color(0xFF4E342E), Color(0xFF8D6E63)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        totalAlerts == 0
                            ? Icons.check_circle_outline
                            : Icons.notifications_active_outlined,
                        color: Colors.white,
                        size: 42,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              totalAlerts == 0
                                  ? "You're all caught up!"
                                  : '$totalAlerts alerts need attention',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              totalAlerts == 0
                                  ? 'No active alerts at the moment.'
                                  : 'Stay ahead of stock and expiry issues.',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filters.map((filter) {
                    return ChoiceChip(
                      label: Text('$filter (${alertCounts[filter] ?? 0})'),
                      selected: selectedFilter == filter,
                      onSelected: (_) {
                        changeFilter(filter);
                      },
                    );
                  }).toList(),
                ),
              ),

              for (final batch in batches)
                buildAlertCard(
                  title: batch.productName,
                  subtitle: batch.isExpired
                      ? 'Expired'
                      : StockUtils.daysText(batch.daysLeft),
                  color: batch.isExpired
                      ? Colors.red.shade700
                      : Colors.deepOrange.shade700,
                  icon: batch.isExpired
                      ? Icons.error_outline_rounded
                      : Icons.schedule_rounded,
                  onTap: () => openProduct(batch.productName, products),
                ),

              if (batches.isEmpty && lowStock.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 64,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle_outline_rounded,
                          size: 56,
                          color: Colors.green.shade600,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        selectedFilter == 'All'
                            ? "You're all caught up!"
                            : 'No matching alerts',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        selectedFilter == 'All'
                            ? 'No stock or expiration warnings at the moment.'
                            : 'There are no alerts for the selected filter.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

              for (final product in lowStock)
                buildAlertCard(
                  title: product.name,
                  subtitle: 'Low stock',
                  color: Colors.amber.shade800,
                  icon: Icons.inventory_2_outlined,
                  onTap: () => openProduct(product.name, products),
                ),
            ],
          ),
        );
      },
    );
  }
}
