import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String buyerId;
  final String farmerId;
  final String productId;
  final String productName;
  final double quantity;
  final double totalPrice;
  final String status;
  final Timestamp createdAt;

  const OrderModel({
    required this.id,
    required this.buyerId,
    required this.farmerId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return OrderModel(
      id: doc.id,
      buyerId: (data['buyerId'] ?? '') as String,
      farmerId: (data['farmerId'] ?? '') as String,
      productId: (data['productId'] ?? '') as String,
      productName: (data['productName'] ?? '') as String,
      quantity: ((data['quantity'] ?? 0) as num).toDouble(),
      totalPrice: ((data['totalPrice'] ?? 0) as num).toDouble(),
      status: (data['status'] ?? 'pending') as String,
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'buyerId': buyerId,
      'farmerId': farmerId,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': createdAt,
    };
  }
}

