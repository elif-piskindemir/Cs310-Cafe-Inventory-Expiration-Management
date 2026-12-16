import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../stock/stock_data.dart';
import '../inventory/product_info.dart';
import '../inventory/product_details_screen.dart';

import '../../services/alert_pref_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String selectedFilter = 'All';

  final List<String> filters = ['All', 'Expired', 'Expiring', 'Low Stock'];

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

  Future<void> openProduct(String productName) async {
    final matches = ProductCatalog.products
        .where((p) => p.name == productName)
        .toList();

    if (matches.isEmpty) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(product: matches.first),
      ),
    );

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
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
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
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

    final lowStock = ProductCatalog.products.where((p) {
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
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: filters.map((filter) {
                return ChoiceChip(
                  label: Text(filter),
                  selected: selectedFilter == filter,
                  onSelected: (_) {
                    changeFilter(filter);
                  },
                );
              }).toList(),
            ),
          ),

          for (final batch in batches)
            ListTile(
              leading: Icon(
                batch.isExpired
                    ? Icons.error_outline
                    : Icons.warning_amber_outlined,
              ),
              title: Text(batch.productName),
              subtitle: Text(
                batch.isExpired
                    ? 'Expired'
                    : StockUtils.daysText(batch.daysLeft),
              ),
              onTap: () => openProduct(batch.productName),
            ),
          if (batches.isEmpty && lowStock.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No alerts found')),
            ),
          for (final product in lowStock)
            ListTile(
              leading: const Icon(Icons.inventory_outlined),
              title: Text(product.name),
              subtitle: const Text('Low stock'),
              onTap: () => openProduct(product.name),
            ),
        ],
      ),
    );
  }
}
