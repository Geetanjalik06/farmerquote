import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:uuid/uuid.dart';

import '../models/product_model.dart';

class ProductRepository {
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final Uuid _uuid;

  ProductRepository({
    FirebaseFirestore? db,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
    Uuid? uuid,
  })  : _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _uuid = uuid ?? const Uuid();

  Stream<List<ProductModel>> watchMyProducts() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream<List<ProductModel>>.empty();
    return _db
        .collection('products')
        .where('farmerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(ProductModel.fromFirestore).toList(),
        );
  }

  Future<double> fetchMarketPrice(String cropName) async {
    final doc = await _db.collection('market_prices').doc(cropName).get();
    if (!doc.exists) return 0;
    final data = doc.data() ?? <String, dynamic>{};
    return ((data['price'] ?? 0) as num).toDouble();
  }

  Future<String> fetchMarketUnit(String cropName) async {
    final doc = await _db.collection('market_prices').doc(cropName).get();
    if (!doc.exists) return 'kg';
    final data = doc.data() ?? <String, dynamic>{};
    return (data['unit'] ?? 'kg') as String;
  }

  // ── Upload image with compression ──
  Future<String> uploadProductImage(File imageFile) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Not logged in');
    final id = _uuid.v4();

    print('🔵 Compressing image...');
    final compressed = await FlutterImageCompress.compressWithFile(
      imageFile.absolute.path,
      quality: 60,
      minWidth: 600,
      minHeight: 600,
    );
    print('🔵 Compressed size: ${compressed?.length ?? 0} bytes');

    final imageRef = _storage.ref().child('products/$uid/$id.jpg');

    if (compressed != null) {
      await imageRef.putData(compressed);
    } else {
      await imageRef.putFile(imageFile);
    }

    final url = await imageRef.getDownloadURL();
    print('🟢 Image uploaded successfully: $url');
    return url;
  }

  // ── Add product — image is optional ──
  Future<ProductModel> addProduct({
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
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Not logged in');

    final id = _uuid.v4();

    print('🟡 addProduct called. imageFile=$imageFile imageUrl=$imageUrl');

    String finalImageUrl = imageUrl;
    if (finalImageUrl.isEmpty && imageFile != null) {
      try {
        print('🔵 Starting image upload...');
        finalImageUrl = await uploadProductImage(imageFile);
        print('🟢 Image uploaded: $finalImageUrl');
      } catch (e) {
        print('🔴 Image upload failed: $e');
        finalImageUrl = '';
      }
    } else {
      print('🟡 Skipping upload. imageUrl=$imageUrl imageFile=$imageFile');
    }

    print('🟡 Saving product with imageUrl=$finalImageUrl');

    final product = ProductModel(
      id: id,
      farmerId: uid,
      farmerName: farmerName,
      name: name,
      category: category,
      farmerPrice: farmerPrice,
      marketPrice: marketPrice,
      unit: unit,
      quantity: quantity,
      imageUrl: finalImageUrl,
      isAvailable: isAvailable,
      farmerLocation: farmerLocation,
      createdAt: Timestamp.now(),
    );

    await _db.collection('products').doc(id).set(product.toMap());
    print('🟢 Product saved to Firestore!');
    return product;
  }

  Future<void> toggleAvailability(String productId, bool isAvailable) async {
    await _db.collection('products').doc(productId).update({
      'isAvailable': isAvailable,
    });
  }

  Future<void> deleteProduct(String productId, {String? imageUrl}) async {
    await _db.collection('products').doc(productId).delete();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        await _storage.refFromURL(imageUrl).delete();
      } catch (_) {}
    }
  }
}
