import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/batch.dart';

// FEFO RESULT
class Deduction {
  final Batch batch;
  final double amount;

  const Deduction({required this.batch, required this.amount});
}

// UTILS
class StockUtils {
  static String formatQty(double q) {
    if (q == q.roundToDouble()) {
      return q.toInt().toString();
    }
    return q.toStringAsFixed(1);
  }

  static double round2(double v) => double.parse(v.toStringAsFixed(2));

  static String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  static String formatDateTime(DateTime d) {
    final minute = d.minute < 10 ? '0${d.minute}' : '${d.minute}';
    return '${formatDate(d)} ${d.hour}:$minute';
  }

  static DateTime toDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  static int daysUntil(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    return day.difference(today).inDays;
  }

  static String daysText(int days) {
    if (days < 0) return 'Expired';
    if (days == 0) return 'Expires today';
    if (days == 1) return '1 day remaining';
    return '$days days remaining';
  }

  static List<Deduction> calculateFefo(
    List<Batch> batches,
    double quantity,
    String? firstBatchId,
  ) {
    final available = batches.where((b) => !b.isExpired).toList();
    available.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    if (firstBatchId != null) {
      final chosen = available.where((b) => b.id == firstBatchId).toList();
      if (chosen.isNotEmpty) {
        available.remove(chosen.first);
        available.insert(0, chosen.first);
      }
    }

    final result = <Deduction>[];
    double remaining = quantity;

    for (final batch in available) {
      if (remaining <= 0) break;
      final take = remaining < batch.quantity ? remaining : batch.quantity;
      result.add(Deduction(batch: batch, amount: take));
      remaining = round2(remaining - take);
    }
    return result;
  }
}
