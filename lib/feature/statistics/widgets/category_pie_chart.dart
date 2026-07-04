import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/database/daos.dart';

class CategoryPieChart extends StatelessWidget {
  final List<CategoryStat> stats;
  final String symbol;

  const CategoryPieChart({
    super.key,
    required this.stats,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final activeStats = stats.where((s) => s.total > 0).toList();

    if (activeStats.isEmpty) {
      return const Center(child: Text('暂无数据'));
    }

    final totalExpense = activeStats.fold<double>(0, (sum, s) => sum + s.total);

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sections: activeStats.map((s) {
              return PieChartSectionData(
                value: s.total,
                title: s.percentage >= 5 ? '${s.percentage.toStringAsFixed(0)}%' : '',
                radius: 70,
                titleStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                color: _parseColor(s.color),
              );
            }).toList(),
            sectionsSpace: 2,
            centerSpaceRadius: 50,
          ),
        ),
        // Center total
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '总支出',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            Text(
              '$symbol${totalExpense.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
