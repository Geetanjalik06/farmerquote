import 'package:cloud_firestore/cloud_firestore.dart';

class FarmerModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String profileImageUrl;
  final GeoPoint location;
  final String address;
  final double rating;
  final double totalSales;
  final String fcmToken;
  final Timestamp createdAt;

  const FarmerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.profileImageUrl,
    required this.location,
    required this.address,
    required this.rating,
    required this.totalSales,
    required this.fcmToken,
    required this.createdAt,
  });

  factory FarmerModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return FarmerModel(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      profileImageUrl: (data['profileImageUrl'] ?? '') as String,
      location: (data['location'] ?? const GeoPoint(0, 0)) as GeoPoint,
      address: (data['address'] ?? '') as String,
      rating: ((data['rating'] ?? 0) as num).toDouble(),
      totalSales: ((data['totalSales'] ?? 0) as num).toDouble(),
      fcmToken: (data['fcmToken'] ?? '') as String,
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'location': location,
      'address': address,
      'rating': rating,
      'totalSales': totalSales,
      'fcmToken': fcmToken,
      'createdAt': createdAt,
    };
  }
}

