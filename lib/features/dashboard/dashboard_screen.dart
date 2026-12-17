import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cafe_provider.dart';
import '../stock/stock_data.dart';
import '../inventory/product_info.dart';
import '../../services/product_service.dart';
import 'stock_watchlist_section.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ProductService _productService = ProductService();

  Stream<List<ProductInfo>>? _productsStream;
  String? _streamCafeId;

  Stream<List<ProductInfo>> getProductsStream(String cafeId) {
    if (_streamCafeId != cafeId) {
      _streamCafeId = cafeId;
      _productsStream = _productService.watchProducts(cafeId);
    }

    return _productsStream!;
  }

  Widget buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: color.withAlpha(18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withAlpha(40)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              maxLines: 2,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final cafeId = context.watch<CafeProvider>().activeCafeId;

    if (cafeId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: const Center(child: Text('Please select a cafe first.')),
      );
    }

    if (stock.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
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
        appBar: AppBar(title: const Text('Dashboard')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<List<ProductInfo>>(
      stream: getProductsStream(cafeId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Dashboard')),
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
            appBar: AppBar(title: const Text('Dashboard')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final products = snapshot.data ?? [];

        final expiringSoon = stock.batches
            .where((b) => b.quantity > 0 && b.daysLeft >= 0 && b.daysLeft <= 2)
            .toList();

        final expired = stock.batches
            .where((b) => b.quantity > 0 && b.isExpired)
            .toList();

        final lowStock = products
            .where((p) => stock.availableQuantity(p.name) < p.minimumStock)
            .toList();
        final watchlistProducts = <WatchlistProduct>[];

        for (final product in products) {
          final notes = <String>[];

          if (lowStock.contains(product)) {
            notes.add('Low stock');
          }

          if (expiringSoon.any((b) => b.productName == product.name)) {
            notes.add('Expiring soon');
          }

          if (expired.any((b) => b.productName == product.name)) {
            notes.add('Expired batch');
          }

          if (notes.isNotEmpty) {
            watchlistProducts.add(
              WatchlistProduct(
                id: product.id ?? product.name,
                name: product.name,
                note: notes.join(' • '),
                quantity: stock.availableQuantity(product.name),
                minimumStock: product.minimumStock,
                unit: product.unit,
              ),
            );
          }
        }

        final totalProducts = products.length;
        final attentionCount = watchlistProducts.length;
        final healthyCount = totalProducts - attentionCount;

        final healthRatio = totalProducts == 0
            ? 0.0
            : healthyCount / totalProducts;

        final healthPercentage = (healthRatio * 100).round();

        return Scaffold(
          appBar: AppBar(title: const Text('Dashboard')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (products.isEmpty || stock.batches.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(
                      products.isEmpty
                          ? 'No products found'
                          : 'No stock batches yet',
                    ),
                    subtitle: const Text(
                      'Visit Inventory to manage your stock.',
                    ),
                  ),
                ),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4E342E), Color(0xFF8D6E63)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CAFESTOCK',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Welcome back!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Keep your inventory fresh.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            MaterialLocalizations.of(context)
                                .formatFullDate(DateTime.now()),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.coffee_rounded,
                      size: 52,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Inventory Overview',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 180,
                children: [
                  buildStatCard(
                    title: 'Total Products',
                    value: products.length,
                    icon: Icons.inventory_2_outlined,
                    color: Colors.brown,
                  ),
                  buildStatCard(
                    title: 'Expiring Soon',
                    value: expiringSoon.length,
                    icon: Icons.schedule_rounded,
                    color: Colors.deepOrange.shade700,
                  ),
                  buildStatCard(
                    title: 'Expired Batches',
                    value: expired.length,
                    icon: Icons.error_outline_rounded,
                    color: Colors.red.shade700,
                  ),
                  buildStatCard(
                    title: 'Low Stock Products',
                    value: lowStock.length,
                    icon: Icons.trending_down_rounded,
                    color: Colors.amber.shade800,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.green.withAlpha(40)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Inventory Health',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          SizedBox(
                            width: 105,
                            height: 105,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 105,
                                  height: 105,
                                  child: CircularProgressIndicator(
                                    value: healthRatio,
                                    strokeWidth: 10,
                                    backgroundColor: Colors.green.withAlpha(25),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.green.shade700,
                                    ),
                                    strokeCap: StrokeCap.round,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      totalProducts == 0
                                          ? '—'
                                          : '$healthPercentage%',
                                      style: TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                    const Text(
                                      'Healthy',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.green.shade700,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '$healthyCount healthy products',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      color: Colors.orange.shade700,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '$attentionCount need attention',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  totalProducts == 0
                                      ? 'No products available yet.'
                                      : 'Keep your inventory under control.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              // LOCAL IMAGE
              const Text(
                'Our Cafe',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 12),

              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/cafe_banner.jpg',
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 150,
                      child: Center(
                        child: Text('Local image could not be loaded'),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // NETWORK IMAGE
              const Text(
                'Coffee Inspiration',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 12),

              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=800',
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }

                    return const SizedBox(
                      height: 150,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 150,
                      child: Center(
                        child: Text('Network image could not be loaded'),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // STOCK WATCHLIST
              StockWatchlistSection(
                key: ValueKey(cafeId),
                products: watchlistProducts,
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
