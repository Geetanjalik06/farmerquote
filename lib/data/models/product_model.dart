import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String farmerId;
  final String farmerName;
  final String name;
  final String category;
  final double farmerPrice;
  final double marketPrice;
  final String unit;
  final double quantity;
  final String imageUrl;
  final bool isAvailable;
  final GeoPoint farmerLocation;
  final Timestamp createdAt;

  const ProductModel({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.name,
    required this.category,
    required this.farmerPrice,
    required this.marketPrice,
    required this.unit,
    required this.quantity,
    required this.imageUrl,
    required this.isAvailable,
    required this.farmerLocation,
    required this.createdAt,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return ProductModel(
      id: doc.id,
      farmerId: (data['farmerId'] ?? '') as String,
      farmerName: (data['farmerName'] ?? '') as String,
      name: (data['name'] ?? '') as String,
      category: (data['category'] ?? '') as String,
      farmerPrice: ((data['farmerPrice'] ?? 0) as num).toDouble(),
      marketPrice: ((data['marketPrice'] ?? 0) as num).toDouble(),
      unit: (data['unit'] ?? 'kg') as String,
      quantity: ((data['quantity'] ?? 0) as num).toDouble(),
      imageUrl: (data['imageUrl'] ?? '') as String,
      isAvailable: (data['isAvailable'] ?? true) as bool,
      farmerLocation:
          (data['farmerLocation'] ?? const GeoPoint(0, 0)) as GeoPoint,
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'farmerId': farmerId,
      'farmerName': farmerName,
      'name': name,
      'category': category,
      'farmerPrice': farmerPrice,
      'marketPrice': marketPrice,
      'unit': unit,
      'quantity': quantity,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'farmerLocation': farmerLocation,
      'createdAt': createdAt,
    };
  }
}

