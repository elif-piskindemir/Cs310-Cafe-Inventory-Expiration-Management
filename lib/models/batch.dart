import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/stock_utils.dart';

// BATCH MODEL
class Batch {
  final String id;
  final String label;
  final String productName;
  final String unit;
  final double quantity;
  final DateTime expiryDate;
  final DateTime receivedDate;
  final String location;
  final String createdBy;
  final DateTime createdAt;

  const Batch({
    required this.id,
    required this.label,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.expiryDate,
    required this.receivedDate,
    required this.location,
    required this.createdBy,
    required this.createdAt,
  });

  int get daysLeft => StockUtils.daysUntil(expiryDate);

  bool get isExpired => daysLeft < 0;

  // FIRESTORE CONVERSION
  factory Batch.fromMap(String id, Map<String, dynamic> map) {
    return Batch(
      id: id,
      label: map['label'] as String? ?? 'Batch',
      productName: map['productName'] as String? ?? '',
      unit: map['unit'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      expiryDate: StockUtils.toDate(map['expiryDate']),
      receivedDate: StockUtils.toDate(map['receivedDate']),
      location: map['location'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: StockUtils.toDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'productName': productName,
      'unit': unit,
      'quantity': quantity,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'receivedDate': Timestamp.fromDate(receivedDate),
      'location': location,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
