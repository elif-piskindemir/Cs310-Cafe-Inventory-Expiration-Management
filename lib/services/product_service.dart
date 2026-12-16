
import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/inventory/product_info.dart';

class ProductService {
  final FirebaseFirestore _firestore;

  ProductService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _products(String cafeId) {
    return _firestore
        .collection('cafes')
        .doc(cafeId)
        .collection('products');
  }

  CollectionReference<Map<String, dynamic>> _batches(String cafeId) {
    return _firestore
        .collection('cafes')
        .doc(cafeId)
        .collection('batches');
  }

  // READ: Listen for real-time product updates.
  Stream<List<ProductInfo>> watchProducts(String cafeId) {
    return _products(cafeId).snapshots().map((snapshot) {
      final products = snapshot.docs.map((doc) {
        return ProductInfo.fromMap(doc.id, doc.data());
      }).toList();

      products.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return products;
    });
  }

  // CHECK: Prevent duplicate product names.
  Future<bool> nameExists(
      String cafeId,
      String name, {
        String? excludeId,
      }) async {
    final snapshot = await _products(cafeId).get();

    return snapshot.docs.any((doc) {
      if (doc.id == excludeId) return false;

      final existingName = doc.data()['name'] as String? ?? '';

      return existingName.trim().toLowerCase() ==
          name.trim().toLowerCase();
    });
  }

  // CREATE: Add a new product.
  Future<void> addProduct(String cafeId, ProductInfo product) async {
    final data = product.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _products(cafeId).add(data);
  }

  // UPDATE: Edit an existing product.
  Future<void> updateProduct(
      String cafeId,
      ProductInfo product,
      ) async {
    if (product.id == null || product.id!.isEmpty) {
      throw StateError('Product ID is missing.');
    }

    await _products(cafeId).doc(product.id).update({
      ...product.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE: A product cannot be deleted if it has batches.
  Future<void> deleteProduct(
      String cafeId,
      ProductInfo product,
      ) async {
    final batches = await _batches(cafeId)
        .where('productName', isEqualTo: product.name)
        .limit(1)
        .get();

    if (batches.docs.isNotEmpty) {
      throw StateError(
        'Cannot delete this product because it has existing batches.',
      );
    }

    if (product.id == null || product.id!.isEmpty) {
      throw StateError('Product ID is missing.');
    }

    await _products(cafeId).doc(product.id).delete();
  }
}
