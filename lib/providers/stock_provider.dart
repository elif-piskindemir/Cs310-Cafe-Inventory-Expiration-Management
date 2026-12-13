import 'dart:async';

import 'package:flutter/material.dart';

import '../models/batch.dart';
import '../models/stock_transaction.dart';
import '../services/stock_service.dart';
import '../utils/stock_utils.dart';

// SHARED STOCK STATE
class StockProvider extends ChangeNotifier {
  final StockService _service = StockService();

  StreamSubscription<List<Batch>>? _batchSubscription;
  StreamSubscription<List<StockTransaction>>? _transactionSubscription;

  String? _cafeId;
  List<Batch> _batches = [];
  List<StockTransaction> _transactions = [];
  bool _batchesLoaded = false;
  bool _transactionsLoaded = false;
  String? _error;

  // GETTERS
  String? get cafeId => _cafeId;
  bool get hasCafe => _cafeId != null;
  String? get error => _error;
  bool get isLoading =>
      hasCafe && _error == null && (!_batchesLoaded || !_transactionsLoaded);
  List<Batch> get batches => _batches;

  // CAFE SELECTION
  void setCafe(String? cafeId) {
    if (cafeId == _cafeId) return;

    _batchSubscription?.cancel();
    _transactionSubscription?.cancel();

    _cafeId = cafeId;
    _batches = [];
    _transactions = [];
    _batchesLoaded = false;
    _transactionsLoaded = false;
    _error = null;

    if (cafeId == null) return;

    _batchSubscription = _service.watchBatches(cafeId).listen(
      (list) {
        _batches = list;
        _batchesLoaded = true;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Could not load batches. Check your connection.';
        notifyListeners();
      },
    );

    _transactionSubscription = _service.watchTransactions(cafeId).listen(
      (list) {
        _transactions = list;
        _transactionsLoaded = true;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Could not load transaction history.';
        notifyListeners();
      },
    );
  }

  void retry() {
    final id = _cafeId;
    _cafeId = null;
    setCafe(id);
    notifyListeners();
  }

  // READING
  List<Batch> batchesFor(String productName) {
    final list = _batches.where((b) => b.productName == productName).toList();
    list.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    return list;
  }

  List<Batch> usableBatchesFor(String productName) {
    return batchesFor(productName).where((b) => !b.isExpired).toList();
  }

  double availableQuantity(String productName) {
    return usableBatchesFor(productName)
        .fold<double>(0, (sum, b) => sum + b.quantity);
  }

  List<StockTransaction> history() => _transactions;

  String nextLabelFor(String productName) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final used = batchesFor(productName).map((b) => b.label).toList();
    int index = _transactions
        .where((t) =>
            t.type == StockTransaction.addBatch &&
            t.productName == productName)
        .length;

    String label = 'Batch ${letters[index % 26]}';
    while (used.contains(label) && index < 100) {
      index++;
      label = 'Batch ${letters[index % 26]}';
    }
    return label;
  }

  // CHANGING
  Future<void> addBatch({
    required String productName,
    required String unit,
    required double quantity,
    required DateTime expiryDate,
    required DateTime receivedDate,
    required String location,
  }) async {
    final batch = Batch(
      id: '',
      label: nextLabelFor(productName),
      productName: productName,
      unit: unit,
      quantity: quantity,
      expiryDate: expiryDate,
      receivedDate: receivedDate,
      location: location,
      createdBy: '',
      createdAt: DateTime.now(),
    );
    await _service.addBatch(_requireCafe(), batch);
  }

  Future<void> consume(List<Deduction> deductions, {required bool manual}) {
    return _service.consume(_requireCafe(), deductions, manual: manual);
  }

  Future<void> waste(Batch batch, double amount, String reason) {
    return _service.waste(_requireCafe(), batch, amount, reason);
  }

  Future<void> adjust(Batch batch, double countedQuantity, String reason) {
    return _service.adjust(_requireCafe(), batch, countedQuantity, reason);
  }

  Future<void> deleteBatch(Batch batch, String reason) {
    return _service.deleteBatch(_requireCafe(), batch, reason);
  }

  String _requireCafe() {
    final id = _cafeId;
    if (id == null) {
      throw Exception('No cafe selected');
    }
    return id;
  }

  @override
  void dispose() {
    _batchSubscription?.cancel();
    _transactionSubscription?.cancel();
    super.dispose();
  }
}
