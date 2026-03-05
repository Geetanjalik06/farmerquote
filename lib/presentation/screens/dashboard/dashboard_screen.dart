import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/providers/language_provider.dart';
import '../../../domain/providers/order_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/green_header.dart';
import '../../widgets/status_badge.dart';
import '../map/farmer_map_screen.dart';
import '../products/add_product_screen.dart';

class DashboardScreen extends ConsumerWidget {
  static const routeName = 'dashboard';
  static const routePath = '/dashboard';

  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final weeklySales = ref.watch(weeklySalesProvider);
    final recentOrders = ref.watch(myOrdersProvider(null));

    final totalSales = recentOrders.whenOrNull(
          data: (orders) => orders.fold<double>(0, (s, o) => s + o.totalPrice),
        ) ??
        0;
    final totalOrders = recentOrders.whenOrNull(data: (o) => o.length) ?? 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title: lang == AppLanguage.english
                  ? 'Good morning 🌾'
                  : 'శుభోదయం 🌾',
              subtitle: lang == AppLanguage.english
                  ? "Here's what's happening on your farm today."
                  : 'ఈరోజు మీ పొలంలో ఏమి జరుగుతుందో ఇక్కడ ఉంది.',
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
              bottom: Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      label: lang == AppLanguage.english
                          ? "Today's Sales"
                          : 'ఈరోజు అమ్మకాలు',
                      value: '₹${totalSales.toStringAsFixed(0)}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatBox(
                      label: AppStrings.get(lang, 'total_orders'),
                      value: '$totalOrders',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatBox(
                      label: lang == AppLanguage.english
                          ? 'Active Products'
                          : 'క్రియాశీల ఉత్పత్తులు',
                      value: '0',
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {},
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang == AppLanguage.english
                                ? 'Weekly Sales'
                                : 'వారపు అమ్మకాలు',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 180,
                            child: weeklySales.when(
                              loading: () => const Center(
                                  child: CircularProgressIndicator()),
                              error: (e, _) => Center(child: Text('Error: $e')),
                              data: (days) {
                                final maxY = days
                                        .map((d) => d.total)
                                        .fold<double>(
                                            0, (a, b) => a > b ? a : b) *
                                    1.3;
                                return BarChart(
                                  BarChartData(
                                    maxY: maxY < 100 ? 100 : maxY,
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (v) => FlLine(
                                        color:
                                            Colors.grey.withValues(alpha: 0.15),
                                        strokeWidth: 1,
                                      ),
                                    ),
                                    borderData: FlBorderData(show: false),
                                    titlesData: FlTitlesData(
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 42,
                                          getTitlesWidget: (v, _) => Text(
                                            '₹${v.toInt()}',
                                            style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                      rightTitles: const AxisTitles(
                                          sideTitles:
                                              SideTitles(showTitles: false)),
                                      topTitles: const AxisTitles(
                                          sideTitles:
                                              SideTitles(showTitles: false)),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (v, _) {
                                            final day = days[v.toInt()].day;
                                            const weekdays = [
                                              'Mon',
                                              'Tue',
                                              'Wed',
                                              'Thu',
                                              'Fri',
                                              'Sat',
                                              'Sun'
                                            ];
                                            const weekdaysTe = [
                                              'సో',
                                              'మం',
                                              'బు',
                                              'గు',
                                              'శు',
                                              'శ',
                                              'ఆ'
                                            ];
                                            final label = lang ==
                                                    AppLanguage.english
                                                ? weekdays[day.weekday - 1]
                                                : weekdaysTe[day.weekday - 1];
                                            return Text(
                                              label,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    barGroups: days
                                        .asMap()
                                        .entries
                                        .map(
                                          (e) => BarChartGroupData(
                                            x: e.key,
                                            barRods: [
                                              BarChartRodData(
                                                toY: e.value.total,
                                                color: e.value.total > 0
                                                    ? const Color(0xFF2D6A4F)
                                                    : Colors.grey
                                                        .withValues(alpha: 0.3),
                                                width: 22,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                    barTouchData: BarTouchData(
                                      touchTooltipData: BarTouchTooltipData(
                                        getTooltipItem: (group, _, rod, __) =>
                                            BarTooltipItem(
                                          '₹${rod.toY.toStringAsFixed(0)}',
                                          const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.get(lang, 'recent_orders'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              TextButton(
                                onPressed: () {},
                                child: Text(
                                  lang == AppLanguage.english
                                      ? 'See all'
                                      : 'అన్నీ చూడు',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          recentOrders.when(
                            loading: () => const Center(
                                child: CircularProgressIndicator()),
                            error: (e, _) => Center(child: Text('Error: $e')),
                            data: (orders) {
                              if (orders.isEmpty) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      AppStrings.get(lang, 'no_orders'),
                                    ),
                                  ),
                                );
                              }
                              final recent = orders.take(3).toList();
                              return Column(
                                children: recent.map((o) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${o.productName} · ${o.quantity} kg',
                                          ),
                                        ),
                                        StatusBadge(status: o.status),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 6),
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.push(FarmerMapScreen.routePath),
                            icon: const Icon(Icons.map_outlined),
                            label: Text(
                              lang == AppLanguage.english
                                  ? 'Open map (buyer pins)'
                                  : 'మ్యాప్ తెరవండి',
                            ),
                          ),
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
      // ── FIXED: Now navigates to Add Product screen ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AddProductScreen.routePath),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.get(lang, 'add_product')),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
