import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/batch.dart';
import '../models/stock_transaction.dart';
import '../utils/stock_utils.dart';

// FIRESTORE ACCESS FOR BATCHES AND TRANSACTIONS
class StockService {
  CollectionReference<Map<String, dynamic>> _batches(String cafeId) {
    return FirebaseFirestore.instance
        .collection('cafes')
        .doc(cafeId)
        .collection('batches');
  }

  CollectionReference<Map<String, dynamic>> _transactions(String cafeId) {
    return FirebaseFirestore.instance
        .collection('cafes')
        .doc(cafeId)
        .collection('transactions');
  }

  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // READ
  Stream<List<Batch>> watchBatches(String cafeId) {
    return _batches(cafeId).orderBy('expiryDate').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Batch.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<StockTransaction>> watchTransactions(String cafeId) {
    return _transactions(cafeId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StockTransaction.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // CREATE
  Future<void> addBatch(String cafeId, Batch batch) async {
    final data = batch.toMap();
    data['createdBy'] = _userId;
    data['createdAt'] = Timestamp.now();

    final doc = await _batches(cafeId).add(data);

    await _record(
      cafeId,
      type: StockTransaction.addBatch,
      batchId: doc.id,
      batch: batch,
      change: batch.quantity,
      note: 'Received • ${batch.location}',
    );
  }

  // UPDATE
  Future<void> consume(
    String cafeId,
    List<Deduction> deductions, {
    required bool manual,
  }) async {
    for (final d in deductions) {
      await _setQuantity(cafeId, d.batch, d.batch.quantity - d.amount);
      await _record(
        cafeId,
        type: StockTransaction.consume,
        batchId: d.batch.id,
        batch: d.batch,
        change: -d.amount,
        note: manual ? 'Manual batch choice' : 'FEFO automatic deduction',
      );
    }
  }

  Future<void> waste(
    String cafeId,
    Batch batch,
    double amount,
    String reason,
  ) async {
    await _setQuantity(cafeId, batch, batch.quantity - amount);
    await _record(
      cafeId,
      type: StockTransaction.waste,
      batchId: batch.id,
      batch: batch,
      change: -amount,
      note: reason,
    );
  }

  Future<void> adjust(
    String cafeId,
    Batch batch,
    double countedQuantity,
    String reason,
  ) async {
    await _setQuantity(cafeId, batch, countedQuantity);
    await _record(
      cafeId,
      type: StockTransaction.adjust,
      batchId: batch.id,
      batch: batch,
      change: countedQuantity - batch.quantity,
      note: reason,
    );
  }

  // DELETE
  Future<void> deleteBatch(String cafeId, Batch batch, String reason) async {
    await _batches(cafeId).doc(batch.id).delete();
    await _record(
      cafeId,
      type: StockTransaction.deleteBatch,
      batchId: batch.id,
      batch: batch,
      change: -batch.quantity,
      note: reason,
    );
  }

  // HELPERS
  Future<void> _setQuantity(
    String cafeId,
    Batch batch,
    double newQuantity,
  ) async {
    final rounded = StockUtils.round2(newQuantity);

    if (rounded <= 0) {
      await _batches(cafeId).doc(batch.id).delete();
    } else {
      await _batches(cafeId).doc(batch.id).update({'quantity': rounded});
    }
  }

  Future<void> _record(
    String cafeId, {
    required String type,
    required String batchId,
    required Batch batch,
    required double change,
    required String note,
  }) async {
    final transaction = StockTransaction(
      id: '',
      type: type,
      productName: batch.productName,
      batchId: batchId,
      batchLabel: batch.label,
      unit: batch.unit,
      quantityChange: StockUtils.round2(change),
      note: note,
      date: DateTime.now(),
      createdBy: _userId,
    );

    await _transactions(cafeId).add(transaction.toMap());
  }
}
