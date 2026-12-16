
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

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final cafeId = context.watch<CafeProvider>().activeCafeId;

    if (cafeId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: const Center(
          child: Text('Please select a cafe first.'),
        ),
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
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return StreamBuilder<List<ProductInfo>>(
      stream: getProductsStream(cafeId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Dashboard')),
            body: const Center(
              child: Text('Could not load products.'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Dashboard')),
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final products = snapshot.data ?? [];

        final expiringSoon = stock.batches.where(
              (b) =>
          b.quantity > 0 &&
              b.daysLeft >= 0 &&
              b.daysLeft <= 2,
        ).toList();

        final expired = stock.batches.where(
              (b) => b.quantity > 0 && b.isExpired,
        ).toList();

        final lowStock = products.where(
              (p) =>
          stock.availableQuantity(p.name) <
              p.minimumStock,
        ).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard'),
          ),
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

              // TOTAL PRODUCTS
              Card(
                child: ListTile(
                  title: const Text('Total Products'),
                  trailing: Text('${products.length}'),
                ),
              ),

              // EXPIRING SOON
              Card(
                child: ListTile(
                  title: const Text('Expiring Soon'),
                  trailing: Text('${expiringSoon.length}'),
                ),
              ),

              // EXPIRED BATCHES
              Card(
                child: ListTile(
                  title: const Text('Expired Batches'),
                  trailing: Text('${expired.length}'),
                ),
              ),

              // LOW STOCK PRODUCTS
              Card(
                child: ListTile(
                  title: const Text('Low Stock Products'),
                  trailing: Text('${lowStock.length}'),
                ),
              ),

              const SizedBox(height: 24),

              // LOCAL IMAGE
              const Text(
                'Our Cafe',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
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
                        child: Text(
                          'Local image could not be loaded',
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // NETWORK IMAGE
              const Text(
                'Coffee Inspiration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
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
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 150,
                      child: Center(
                        child: Text(
                          'Network image could not be loaded',
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // STOCK WATCHLIST
              const StockWatchlistSection(),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
