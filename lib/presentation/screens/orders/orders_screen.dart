import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/providers/language_provider.dart';
import '../../../domain/providers/order_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/green_header.dart';
import '../../widgets/status_badge.dart';

class OrdersScreen extends ConsumerWidget {
  static const routeName = 'orders';
  static const routePath = '/orders';

  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title: AppStrings.get(lang, 'my_orders'),
              subtitle: lang == AppLanguage.english
                  ? 'Swipe to update order status.'
                  : 'ఆర్డర్ స్థితిని నవీకరించడానికి స్వైప్ చేయండి.',
              trailing: GestureDetector(
                onTap: () => ref.read(languageProvider.notifier).toggle(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white54),
                  ),
                  child: Text(
                    lang == AppLanguage.english ? 'తె' : 'EN',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: DefaultTabController(
                length: 4,
                child: Column(
                  children: [
                    TabBar(
                      isScrollable: true,
                      tabs: [
                        Tab(text: AppStrings.get(lang, 'pending')),
                        Tab(text: AppStrings.get(lang, 'preparing')),
                        Tab(text: AppStrings.get(lang, 'ready')),
                        Tab(text: AppStrings.get(lang, 'delivered')),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _OrdersList(status: 'pending', lang: lang),
                          _OrdersList(status: 'preparing', lang: lang),
                          _OrdersList(status: 'ready', lang: lang),
                          _OrdersList(status: 'delivered', lang: lang),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersList extends ConsumerWidget {
  final String status;
  final AppLanguage lang;

  const _OrdersList({required this.status, required this.lang});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(myOrdersProvider(status));
    return RefreshIndicator(
      onRefresh: () async {},
      child: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Text(
                lang == AppLanguage.english
                    ? 'No $status orders.'
                    : 'ఆర్డర్లు లేవు.',
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final o = orders[i];
              return AppCard(
                onTap: () {},
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${lang == AppLanguage.english ? 'Buyer' : 'కొనుగోలుదారు'}: ${o.buyerId}',
                          ),
                          const SizedBox(height: 6),
                          Text('${o.productName} · ${o.quantity}'),
                          const SizedBox(height: 6),
                          Text('₹${o.totalPrice}'),
                        ],
                      ),
                    ),
                    StatusBadge(status: o.status),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
