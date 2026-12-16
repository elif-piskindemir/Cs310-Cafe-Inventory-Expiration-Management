
class ProductInfo {
  final String? id;
  String name;
  String category;
  String unit;
  String storageLocation;
  double minimumStock;

  ProductInfo({
    this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.storageLocation,
    required this.minimumStock,
  });

  // Convert Firestore data into a ProductInfo object.
  factory ProductInfo.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return ProductInfo(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? 'Other',
      unit: map['unit'] ?? 'pcs',
      storageLocation: map['storageLocation'] ?? 'Shelf',
      minimumStock: (map['minimumStock'] as num?)?.toDouble() ?? 0,
    );
  }

  // Convert a ProductInfo object into Firestore data.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'unit': unit,
      'storageLocation': storageLocation,
      'minimumStock': minimumStock,
    };
  }
}
