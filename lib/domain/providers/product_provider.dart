import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

final myProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(productRepositoryProvider).watchMyProducts();
});

final addProductControllerProvider =
    StateNotifierProvider<AddProductController, AsyncValue<void>>((ref) {
  return AddProductController(ref.watch(productRepositoryProvider));
});

class AddProductController extends StateNotifier<AsyncValue<void>> {
  final ProductRepository _repo;

  AddProductController(this._repo) : super(const AsyncData(null));

  Future<void> addProduct({
    required String farmerName,
    required GeoPoint farmerLocation,
    required String name,
    required String category,
    required double farmerPrice,
    required double marketPrice,
    required String unit,
    required double quantity,
    required bool isAvailable,
    String imageUrl = '',
    File? imageFile,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // ── Upload image first if provided ──
      String finalImageUrl = imageUrl;
      if (finalImageUrl.isEmpty && imageFile != null) {
        try {
          finalImageUrl = await _repo.uploadProductImage(imageFile);
        } catch (_) {
          finalImageUrl = '';
        }
      }

      await _repo.addProduct(
        farmerName: farmerName,
        farmerLocation: farmerLocation,
        name: name,
        category: category,
        farmerPrice: farmerPrice,
        marketPrice: marketPrice,
        unit: unit,
        quantity: quantity,
        isAvailable: isAvailable,
        imageUrl: finalImageUrl,
      );
    });
  }
}
