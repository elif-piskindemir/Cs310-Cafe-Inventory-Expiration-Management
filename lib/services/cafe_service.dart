
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cafe.dart';

class CafeService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CafeService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Future<Cafe> createCafe(String cafeName) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('You must be signed in to create a cafe.');
    }

    final name = cafeName.trim();

    if (name.isEmpty) {
      throw ArgumentError('Cafe name cannot be empty.');
    }

    final document = _firestore.collection('cafes').doc();
    final userDocument = _firestore.collection('users').doc(user.uid);

    final cafe = Cafe(
      id: document.id,
      name: name,
      ownerId: user.uid,
    );

    final batch = _firestore.batch();

    batch.set(document, {
      ...cafe.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(
      userDocument,
      {'activeCafeId': document.id},
      SetOptions(merge: true),
    );

    await batch.commit();

    return cafe;
  }

  Future<Cafe?> getActiveCafe(String userId) async {
    final userDocument =
    await _firestore.collection('users').doc(userId).get();

    final cafeId = userDocument.data()?['activeCafeId'];

    if (cafeId is! String || cafeId.isEmpty) {
      return null;
    }

    final cafeDocument =
    await _firestore.collection('cafes').doc(cafeId).get();

    if (!cafeDocument.exists) {
      return null;
    }

    return Cafe.fromMap(
      cafeDocument.id,
      cafeDocument.data()!,
    );
  }
}
