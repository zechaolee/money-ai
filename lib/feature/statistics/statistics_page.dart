import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../shared/widgets/empty_state.dart';
import 'widgets/category_pie_chart.dart';
import 'widgets/category_ranking.dart';
import 'widgets/daily_trend_chart.dart';

class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(monthlyStatsProvider);
    final month = ref.watch(selectedMonthProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('统计'),
        actions: [
          _TimeRangeDropdown(
            selectedMonth: month,
            onSelected: (date) {
              ref.read(selectedMonthProvider.notifier).state = date;
            },
          ),
        ],
      ),
      body: statsAsync.when(
        data: (stats) {
          if (stats.every((s) => s.total == 0)) {
            return EmptyState(
              icon: Icons.bar_chart,
              message: '📊 暂无数据，先去记一笔吧',
            );
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const SizedBox(height: 8),
              // Pie chart
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '支出分类占比',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 220,
                        child: CategoryPieChart(
                          stats: stats,
                          symbol: settings.currencySymbol,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Category ranking
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '分类排行',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      CategoryRanking(
                        stats: stats,
                        symbol: settings.currencySymbol,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Daily trend
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '每日趋势',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 180,
                        child: DailyTrendChart(month: month),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
      ),
    );
  }
}

class _TimeRangeDropdown extends StatelessWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onSelected;

  const _TimeRangeDropdown({
    required this.selectedMonth,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return PopupMenuButton<DateTime>(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('yyyy年M月', 'zh_CN').format(selectedMonth),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
      onSelected: onSelected,
      itemBuilder: (context) {
        final items = <PopupMenuEntry<DateTime>>[];
        for (int i = 0; i < 6; i++) {
          final month = DateTime(now.year, now.month - i);
          items.add(
            PopupMenuItem(
              value: month,
              child: Text(DateFormat('yyyy年M月', 'zh_CN').format(month)),
            ),
          );
        }
        return items;
      },
    );
  }
}
