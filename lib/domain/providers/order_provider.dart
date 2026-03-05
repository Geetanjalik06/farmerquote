import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/order_model.dart';
import '../../data/repositories/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

final myOrdersProvider =
    StreamProvider.family<List<OrderModel>, String?>((ref, status) {
  return ref.watch(orderRepositoryProvider).watchMyOrders(status: status);
});

final orderStatusControllerProvider =
    StateNotifierProvider<OrderStatusController, AsyncValue<void>>((ref) {
  return OrderStatusController(ref.watch(orderRepositoryProvider));
});

class OrderStatusController extends StateNotifier<AsyncValue<void>> {
  final OrderRepository _repo;

  OrderStatusController(this._repo) : super(const AsyncData(null));

  Future<void> updateStatus({
    required String orderId,
    required String buyerId,
    required String status,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo.updateStatus(
          orderId: orderId, buyerId: buyerId, newStatus: status);
    });
  }
}

// Weekly sales provider — groups orders by day for the bar chart
final weeklySalesProvider = StreamProvider<List<DailySales>>((ref) {
  return ref
      .watch(orderRepositoryProvider)
      .watchMyOrders(status: null)
      .map((orders) {
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return DailySales(
        day: day,
        total: 0,
      );
    });

    for (final order in orders) {
      final orderDate = order.createdAt.toDate();
      for (var i = 0; i < days.length; i++) {
        if (orderDate.year == days[i].day.year &&
            orderDate.month == days[i].day.month &&
            orderDate.day == days[i].day.day) {
          days[i] = DailySales(
            day: days[i].day,
            total: days[i].total + order.totalPrice,
          );
        }
      }
    }
    return days;
  });
});

class DailySales {
  final DateTime day;
  final double total;
  DailySales({required this.day, required this.total});
}
