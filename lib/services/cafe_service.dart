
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

    final cafe = Cafe(
      id: document.id,
      name: name,
      ownerId: user.uid,
    );

    await document.set({
      ...cafe.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return cafe;
  }
}
