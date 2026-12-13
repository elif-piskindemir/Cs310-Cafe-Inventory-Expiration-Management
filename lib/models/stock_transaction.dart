import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/stock_utils.dart';

// STOCK TRANSACTION MODEL
class StockTransaction {
  static const String addBatch = 'Add batch';
  static const String consume = 'Consume';
  static const String waste = 'Waste';
  static const String adjust = 'Adjust';
  static const String deleteBatch = 'Delete batch';

  final String id;
  final String type;
  final String productName;
  final String batchId;
  final String batchLabel;
  final String unit;
  final double quantityChange;
  final String note;
  final DateTime date;
  final String createdBy;

  const StockTransaction({
    required this.id,
    required this.type,
    required this.productName,
    required this.batchId,
    required this.batchLabel,
    required this.unit,
    required this.quantityChange,
    required this.note,
    required this.date,
    required this.createdBy,
  });

  // FIRESTORE CONVERSION
  factory StockTransaction.fromMap(String id, Map<String, dynamic> map) {
    return StockTransaction(
      id: id,
      type: map['type'] as String? ?? adjust,
      productName: map['productName'] as String? ?? '',
      batchId: map['batchId'] as String? ?? '',
      batchLabel: map['batchLabel'] as String? ?? '',
      unit: map['unit'] as String? ?? '',
      quantityChange: (map['quantityChange'] as num?)?.toDouble() ?? 0,
      note: map['note'] as String? ?? '',
      date: StockUtils.toDate(map['date']),
      createdBy: map['createdBy'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'productName': productName,
      'batchId': batchId,
      'batchLabel': batchLabel,
      'unit': unit,
      'quantityChange': quantityChange,
      'note': note,
      'date': Timestamp.fromDate(date),
      'createdBy': createdBy,
    };
  }
}
