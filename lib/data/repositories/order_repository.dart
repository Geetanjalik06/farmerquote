import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  OrderRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Stream<List<OrderModel>> watchMyOrders({String? status}) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream<List<OrderModel>>.empty();

    Query<Map<String, dynamic>> q =
        _db.collection('orders').where('farmerId', isEqualTo: uid);
    if (status != null && status.isNotEmpty) {
      q = q.where('status', isEqualTo: status);
    }
    q = q.orderBy('createdAt', descending: true);

    return q.snapshots().map((snap) => snap.docs.map(OrderModel.fromFirestore).toList());
  }

  Future<void> updateStatus({
    required String orderId,
    required String buyerId,
    required String newStatus,
  }) async {
    await _db.collection('orders').doc(orderId).update({'status': newStatus});

    // Client apps should not send FCM directly. A Cloud Function can listen to
    // this collection and send push notifications to the buyer.
    await _db.collection('notifications').add({
      'type': 'order_status_changed',
      'orderId': orderId,
      'buyerId': buyerId,
      'status': newStatus,
      'createdAt': Timestamp.now(),
    });
  }
}

