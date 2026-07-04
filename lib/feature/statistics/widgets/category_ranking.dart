import 'package:flutter/material.dart';

import '../../../core/database/daos.dart';

class CategoryRanking extends StatelessWidget {
  final List<CategoryStat> stats;
  final String symbol;

  const CategoryRanking({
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

    final maxTotal = activeStats.first.total;

    return Column(
      children: activeStats.asMap().entries.map((entry) {
        final index = entry.key + 1;
        final stat = entry.value;
        final ratio = maxTotal > 0 ? stat.total / maxTotal : 0.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              // Rank number
              SizedBox(
                width: 24,
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
              // Icon
              Text(stat.icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              // Name + bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          stat.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '$symbol${stat.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        color: _parseColor(stat.color),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Percentage
              SizedBox(
                width: 42,
                child: Text(
                  '${stat.percentage.toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
