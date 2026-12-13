import 'package:flutter/material.dart';

import '../../models/batch.dart';
import '../../providers/stock_provider.dart';
import '../../utils/stock_utils.dart';

// LOADING / ERROR / NO CAFE STATE
class StockStateView extends StatelessWidget {
  final StockProvider stock;

  const StockStateView({super.key, required this.stock});

  static bool shouldShow(StockProvider stock) {
    return !stock.hasCafe || stock.isLoading || stock.error != null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (!stock.hasCafe) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No cafe selected. Create or join a cafe first.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (stock.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: colors.error, size: 40),
              const SizedBox(height: 12),
              Text(
                stock.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.error),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: stock.retry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    return const Center(child: CircularProgressIndicator());
  }
}

// BATCH PICKER
class BatchPicker extends StatelessWidget {
  final List<Batch> batches;
  final String? selectedBatchId;
  final void Function(String batchId) onSelected;

  const BatchPicker({
    super.key,
    required this.batches,
    required this.selectedBatchId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (batches.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('No batches available.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final batch in batches)
          Card(
            color: selectedBatchId == batch.id ? colors.primaryContainer : null,
            child: ListTile(
              leading: Icon(
                selectedBatchId == batch.id
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: colors.primary,
              ),
              title: Text(
                '${batch.label} • ${StockUtils.formatQty(batch.quantity)} ${batch.unit}',
              ),
              subtitle: Text(
                '${StockUtils.daysText(batch.daysLeft)} • ${batch.location}',
                style: TextStyle(color: batch.isExpired ? colors.error : null),
              ),
              onTap: () => onSelected(batch.id),
            ),
          ),
      ],
    );
  }
}
