import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/farmer_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final FirebaseMessaging _messaging;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    FirebaseStorage? storage,
    FirebaseMessaging? messaging,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _messaging = messaging ?? FirebaseMessaging.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<FarmerModel> registerFarmer({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String address,
    required GeoPoint location,
    File? profileImage,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;

    // ── FCM token (safe — won't crash if permission denied) ──
    String fcmToken = '';
    try {
      fcmToken = await _messaging.getToken() ?? '';
    } catch (_) {}

    // ── Profile image upload (safe — skips if no image) ──
    String profileUrl = '';
    try {
      if (profileImage != null) {
        final ref = _storage.ref().child('farmers/$uid/profile.jpg');
        await ref.putFile(profileImage);
        profileUrl = await ref.getDownloadURL();
      }
    } catch (_) {}

    final farmer = FarmerModel(
      id: uid,
      name: name,
      phone: phone,
      email: email,
      profileImageUrl: profileUrl,
      location: location,
      address: address,
      rating: 0,
      totalSales: 0,
      fcmToken: fcmToken,
      createdAt: Timestamp.now(),
    );

    // ── Save to Firestore ──
    await _db.collection('farmers').doc(uid).set(farmer.toMap());
    return farmer;
  }

  Stream<FarmerModel?> watchMyFarmerProfile() {
    final uid = currentUser?.uid;
    if (uid == null) return const Stream<FarmerModel?>.empty();
    return _db
        .collection('farmers')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? FarmerModel.fromFirestore(doc) : null);
  }
}
