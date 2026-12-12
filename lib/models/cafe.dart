
import 'package:cloud_firestore/cloud_firestore.dart';

class Cafe {
  final String id;
  final String name;
  final String ownerId;
  final DateTime? createdAt;

  const Cafe({
    required this.id,
    required this.name,
    required this.ownerId,
    this.createdAt,
  });

  factory Cafe.fromMap(
      String id,
      Map<String, dynamic> data,
      ) {
    final timestamp = data['createdAt'];

    return Cafe(
      id: id,
      name: data['name'] as String,
      ownerId: data['ownerId'] as String,
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ownerId': ownerId,
      if (createdAt != null)
        'createdAt': Timestamp.fromDate(createdAt!),
    };
  }
}
