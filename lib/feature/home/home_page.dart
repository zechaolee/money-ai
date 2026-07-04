import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import 'widgets/month_picker.dart';
import 'widgets/summary_card.dart';
import 'widgets/transaction_tile.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final transactionsAsync = ref.watch(monthlyTransactionsProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Money AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, size: 28),
            onPressed: () => context.push('/add'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(monthlySummaryProvider);
          ref.invalidate(monthlyTransactionsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            const SizedBox(height: 8),
            const MonthPicker(),
            const SizedBox(height: 8),
            summaryAsync.when(
              data: (summary) => SummaryCard(
                income: summary.income,
                expense: summary.expense,
                balance: summary.balance,
                symbol: settings.currencySymbol,
              ),
              loading: () => const SummaryCard(income: 0, expense: 0, balance: 0, symbol: '¥'),
              error: (_, __) => const SummaryCard(income: 0, expense: 0, balance: 0, symbol: '¥'),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '交易记录',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            transactionsAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const _EmptyTransactions();
                }
                return _TransactionGroupedList(
                  transactions: transactions,
                  symbol: settings.currencySymbol,
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 8),
                      Text('加载失败: ${e.toString()}'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            '📝 还没有记录，点击 + 记一笔吧',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }
}

class _TransactionGroupedList extends StatelessWidget {
  final List<TransactionWithCategory> transactions;
  final String symbol;

  const _TransactionGroupedList({
    required this.transactions,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<TransactionWithCategory>>{};
    for (final t in transactions) {
      grouped.putIfAbsent(t.transaction.date, () => []).add(t);
    }

    final dates = grouped.keys.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final date in dates) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(
              _formatDate(date),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ),
          ...grouped[date]!.map(
            (t) => TransactionTile(
              transaction: t,
              symbol: symbol,
            ),
          ),
        ],
      ],
    );
  }

  String _formatDate(String dateStr) {
    final date = DateTime.tryParse(dateStr);
    if (date == null) return dateStr;
    final now = DateTime.now();
    if (dateStr == DateFormat('yyyy-MM-dd').format(now)) return '今天';
    final yesterday = now.subtract(const Duration(days: 1));
    if (dateStr == DateFormat('yyyy-MM-dd').format(yesterday)) return '昨天';
    return DateFormat('M月d日 EEEE', 'zh_CN').format(date);
  }
}
