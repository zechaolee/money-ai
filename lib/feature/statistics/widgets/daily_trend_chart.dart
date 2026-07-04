import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';

class DailyTrendChart extends ConsumerWidget {
  final DateTime month;

  const DailyTrendChart({super.key, required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbAsync = ref.watch(databaseProvider);

    return dbAsync.when(
      data: (db) {
        final ym = DateFormat('yyyy-MM').format(month);
        final dailyTotals = db.transactionDao.getDailyTotals(ym);

        // Build data map
        final dataMap = <int, double>{};
        for (final row in dailyTotals) {
          final dateStr = row['date'] as String;
          final day = int.tryParse(dateStr.split('-').last) ?? 0;
          dataMap[day] = (row['total'] as num).toDouble();
        }

        // Days in month
        final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

        if (dataMap.isEmpty) {
          return const Center(
            child: Text('暂无数据', style: TextStyle(color: Colors.grey)),
          );
        }

        final maxY = dataMap.values.reduce((a, b) => a > b ? a : b);

        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY * 1.2,
            barGroups: List.generate(daysInMonth, (i) {
              final day = i + 1;
              final value = dataMap[day] ?? 0;
              return BarChartGroupData(
                x: day,
                barRods: [
                  BarChartRodData(
                    toY: value,
                    color: value > 0
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    width: 6,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(3),
                    ),
                  ),
                ],
              );
            }),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 20,
                  interval: 5,
                  getTitlesWidget: (value, meta) {
                    final day = value.toInt();
                    if (day == 1 || day % 5 == 0) {
                      return Text(
                        '$day',
                        style: const TextStyle(fontSize: 10),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxY > 0 ? maxY / 4 : 1,
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${group.x.toInt()}日\n¥${rod.toY.toStringAsFixed(2)}',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  );
                },
              ),
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('加载失败: $e')),
    );
  }
}
