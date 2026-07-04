import 'package:flutter/material.dart';

import '../../../core/database/daos.dart';

class TransactionTile extends StatelessWidget {
  final TransactionWithCategory transaction;
  final String symbol;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final t = transaction.transaction;
    final c = transaction.category;
    final isIncome = t.type == 'income';
    final amountStr = '${isIncome ? '+' : '-'}$symbol${t.amount.toStringAsFixed(2)}';
    final amountColor = isIncome
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _parseColor(c.color).withAlpha(30),
          child: Text(c.icon, style: const TextStyle(fontSize: 20)),
        ),
        title: Text(
          t.remark.isEmpty ? c.name : t.remark,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: Text(
          c.name,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
        trailing: Text(
          amountStr,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: amountColor,
              ),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
