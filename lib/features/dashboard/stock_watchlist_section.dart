import 'package:flutter/material.dart';

class WatchlistProduct {
  final String id;
  final String name;
  final String note;
  final double quantity;
  final double minimumStock;
  final String unit;

  const WatchlistProduct({
    required this.id,
    required this.name,
    required this.note,
    required this.quantity,
    required this.minimumStock,
    required this.unit,
  });
}

class StockWatchlistSection extends StatefulWidget {
  final List<WatchlistProduct> products;

  const StockWatchlistSection({super.key, required this.products});

  @override
  State<StockWatchlistSection> createState() => _StockWatchlistSectionState();
}

class _StockWatchlistSectionState extends State<StockWatchlistSection> {
  final Set<String> removedProducts = {};

  String formatQuantity(double value) {
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.products
        .where((p) => !removedProducts.contains(p.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Stock Watchlist',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('No products in watchlist.')),
          ),

        for (final product in products) buildProductCard(product),
      ],
    );
  }

  Widget buildProductCard(WatchlistProduct product) {
    final ratio = product.minimumStock > 0
        ? product.quantity / product.minimumStock
        : 1.0;

    final progress = ratio.clamp(0.0, 1.0).toDouble();

    final color = ratio < 0.5
        ? Colors.red.shade700
        : ratio < 1
        ? Colors.orange.shade700
        : Colors.green.shade700;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withAlpha(40)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.inventory_2_outlined, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        product.note,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove from watchlist',
                  onPressed: () {
                    setState(() {
                      removedProducts.add(product.id);
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} removed from watchlist'),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Available stock',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Text(
                  '${formatQuantity(product.quantity)} / '
                  '${formatQuantity(product.minimumStock)} '
                  '${product.unit}',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            if (product.minimumStock > 0) ...[
              const SizedBox(height: 10),

              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: color.withAlpha(25),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${(ratio * 100).round()}% of minimum stock',
                style: TextStyle(fontSize: 11, color: color),
              ),
            ] else
              const Text(
                'No minimum stock threshold',
                style: TextStyle(fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}
