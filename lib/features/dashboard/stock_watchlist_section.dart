import 'package:flutter/material.dart';

class WatchlistProduct {
  final String id;
  final String name;
  final String note;

  const WatchlistProduct({
    required this.id,
    required this.name,
    required this.note,
  });
}

class StockWatchlistSection extends StatefulWidget {
  final List<WatchlistProduct> products;

  const StockWatchlistSection({
    super.key,
    required this.products,
  });

  @override
  State<StockWatchlistSection> createState() =>
      _StockWatchlistSectionState();
}

class _StockWatchlistSectionState
    extends State<StockWatchlistSection> {

  final Set<String> removedProducts = {};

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
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        if (products.isEmpty)
          const Text('No products in watchlist.'),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];

            return Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2),
                title: Text(product.name),
                subtitle: Text(product.note),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove from watchlist',
                  onPressed: () {
                    setState(() {
                      removedProducts.add(product.id);
                    });

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      SnackBar(
                        content: Text(
                          '${product.name} removed from watchlist',
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}