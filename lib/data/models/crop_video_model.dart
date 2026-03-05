import 'package:cloud_firestore/cloud_firestore.dart';

class CropVideoModel {
  final String videoId;
  final String farmerId;
  final String farmerName;
  final String? productId;
  final String productName;
  final String title;
  final String description;
  final String videoUrl;
  final String thumbnailUrl;
  final int duration;
  final int views;
  final int likes;
  final String category;
  final GeoPoint farmerLocation;
  final Timestamp createdAt;
  final bool isPublished;

  const CropVideoModel({
    required this.videoId,
    required this.farmerId,
    required this.farmerName,
    required this.productId,
    required this.productName,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.duration,
    required this.views,
    required this.likes,
    required this.category,
    required this.farmerLocation,
    required this.createdAt,
    required this.isPublished,
  });

  factory CropVideoModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return CropVideoModel(
      videoId: (data['videoId'] ?? doc.id) as String,
      farmerId: (data['farmerId'] ?? '') as String,
      farmerName: (data['farmerName'] ?? '') as String,
      productId: data['productId'] as String?,
      productName: (data['productName'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      videoUrl: (data['videoUrl'] ?? '') as String,
      thumbnailUrl: (data['thumbnailUrl'] ?? '') as String,
      duration: ((data['duration'] ?? 0) as num).toInt(),
      views: ((data['views'] ?? 0) as num).toInt(),
      likes: ((data['likes'] ?? 0) as num).toInt(),
      category: (data['category'] ?? '') as String,
      farmerLocation:
          (data['farmerLocation'] ?? const GeoPoint(0, 0)) as GeoPoint,
      createdAt: (data['createdAt'] ?? Timestamp.now()) as Timestamp,
      isPublished: (data['isPublished'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'videoId': videoId,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'productId': productId,
      'productName': productName,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'duration': duration,
      'views': views,
      'likes': likes,
      'category': category,
      'farmerLocation': farmerLocation,
      'createdAt': createdAt,
      'isPublished': isPublished,
    };
  }
}

