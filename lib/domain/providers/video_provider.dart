import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/crop_video_model.dart';
import '../../data/repositories/video_repository.dart';

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepository();
});

final myVideosProvider = StreamProvider<List<CropVideoModel>>((ref) {
  return ref.watch(videoRepositoryProvider).getMyVideos();
});

final uploadVideoControllerProvider =
    StateNotifierProvider<UploadVideoController, AsyncValue<double>>((ref) {
  return UploadVideoController(ref.watch(videoRepositoryProvider));
});

class UploadVideoController extends StateNotifier<AsyncValue<double>> {
  final VideoRepository _repo;

  UploadVideoController(this._repo) : super(const AsyncData(0));

  Future<void> upload({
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
  }) async {
    state = const AsyncLoading();
    try {
      await _repo.uploadVideo(
        videoFile: videoFile,
        farmerId: farmerId,
        farmerName: farmerName,
        title: title,
        description: description,
        category: category,
        productId: productId,
        productName: productName,
        farmerLocation: farmerLocation,
        isPublished: isPublished,
        durationSeconds: durationSeconds,
        onProgress: (p) => state = AsyncData(p),
      );
      state = const AsyncData(1);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

