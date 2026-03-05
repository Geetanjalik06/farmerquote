import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../models/crop_video_model.dart';

class VideoRepository {
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final Uuid _uuid;

  VideoRepository({
    FirebaseFirestore? db,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
    Uuid? uuid,
  })  : _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _uuid = uuid ?? const Uuid();

  Stream<List<CropVideoModel>> getVideosByFarmer(String farmerId) {
    return _db
        .collection('crop_videos')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(CropVideoModel.fromFirestore).toList());
  }

  Stream<List<CropVideoModel>> getMyVideos() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream<List<CropVideoModel>>.empty();
    return getVideosByFarmer(uid);
  }

  Future<void> deleteVideo(
    String videoId,
    String videoUrl,
    String thumbnailUrl,
  ) async {
    await _db.collection('crop_videos').doc(videoId).delete();
    if (videoUrl.isNotEmpty) {
      await _storage.refFromURL(videoUrl).delete();
    }
    if (thumbnailUrl.isNotEmpty) {
      await _storage.refFromURL(thumbnailUrl).delete();
    }
  }

  Future<void> togglePublish(String videoId, bool isPublished) async {
    await _db.collection('crop_videos').doc(videoId).update({
      'isPublished': isPublished,
    });
  }

  Future<void> updateVideo(String videoId, Map<String, dynamic> data) async {
    await _db.collection('crop_videos').doc(videoId).update(data);
  }

  Future<CropVideoModel> uploadVideo({
    required File videoFile,
    required String farmerId,
    required String farmerName,
    required String title,
    required String description,
    required String category,
    String? productId,
    required String productName,
    required GeoPoint farmerLocation,
    required bool isPublished,
    required int durationSeconds,
    required void Function(double progress) onProgress,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid != farmerId) throw Exception('Not authorized');

    final videoId = _uuid.v4();

    final videoRef =
        _storage.ref().child('crop_videos/$farmerId/$videoId.mp4');
    final thumbRef =
        _storage.ref().child('crop_thumbnails/$farmerId/$videoId.jpg');

    final uploadTask = videoRef.putFile(videoFile);
    late final StreamSubscription sub;
    sub = uploadTask.snapshotEvents.listen((snap) {
      final total = snap.totalBytes;
      if (total <= 0) return;
      onProgress(snap.bytesTransferred / total);
    });

    try {
      await uploadTask;
    } finally {
      await sub.cancel();
    }

    final videoUrl = await videoRef.getDownloadURL();

    Uint8List? thumbBytes;
    try {
      thumbBytes = await VideoThumbnail.thumbnailData(
        video: videoFile.path,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
        timeMs: 1000,
      );
    } catch (_) {
      thumbBytes = null;
    }

    String thumbnailUrl = '';
    if (thumbBytes != null) {
      await thumbRef.putData(
        thumbBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      thumbnailUrl = await thumbRef.getDownloadURL();
    }

    final model = CropVideoModel(
      videoId: videoId,
      farmerId: farmerId,
      farmerName: farmerName,
      productId: productId,
      productName: productName,
      title: title,
      description: description,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      duration: durationSeconds,
      views: 0,
      likes: 0,
      category: category,
      farmerLocation: farmerLocation,
      createdAt: Timestamp.now(),
      isPublished: isPublished,
    );

    await _db.collection('crop_videos').doc(videoId).set(model.toMap());
    return model;
  }
}

