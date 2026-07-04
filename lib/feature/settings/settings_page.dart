import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // ── Budget ──
          _SectionHeader(title: '预算'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Text('月度预算'),
                  const Spacer(),
                  SizedBox(
                    width: 100,
                    child: TextField(
                      controller: TextEditingController(
                        text: settings.monthlyBudget > 0
                            ? settings.monthlyBudget.toStringAsFixed(0)
                            : '',
                      ),
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        hintText: '0',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text('¥', style: TextStyle(fontSize: 16)),
                        ),
                        prefixIconConstraints:
                            BoxConstraints(minWidth: 0, minHeight: 0),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onSubmitted: (value) {
                        final budget = double.tryParse(value) ?? 0;
                        ref
                            .read(settingsProvider.notifier)
                            .setBudget(budget);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ── Currency ──
          _SectionHeader(title: '货币'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Text('货币符号'),
                  const Spacer(),
                  _CurrencyChip(
                    label: '¥',
                    isSelected: settings.currencySymbol == '¥',
                    onTap: () => ref
                        .read(settingsProvider.notifier)
                        .setCurrency('¥'),
                  ),
                  const SizedBox(width: 8),
                  _CurrencyChip(
                    label: '\$',
                    isSelected: settings.currencySymbol == '\$',
                    onTap: () => ref
                        .read(settingsProvider.notifier)
                        .setCurrency('\$'),
                  ),
                  const SizedBox(width: 8),
                  _CurrencyChip(
                    label: '€',
                    isSelected: settings.currencySymbol == '€',
                    onTap: () => ref
                        .read(settingsProvider.notifier)
                        .setCurrency('€'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── AI ──
          _SectionHeader(title: '🤖 AI 功能'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('智能分类'),
                  subtitle: const Text('根据备注自动推荐分类'),
                  value: settings.aiSmartCategory,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .toggleSmartCategory(v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('语音记账'),
                  subtitle: const Text('语音输入金额和分类（即将推出）'),
                  value: settings.aiVoiceInput,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .toggleVoiceInput(v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Data ──
          _SectionHeader(title: '💾 数据'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('导出 CSV'),
                  subtitle: const Text('即将推出'),
                  enabled: false,
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error),
                  title: Text(
                    '清除所有数据',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () => _showClearDataDialog(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── About ──
          _SectionHeader(title: 'ℹ️ 关于'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: const ListTile(
              title: Text('Money AI'),
              subtitle: Text('v1.0.0 · Flutter + Riverpod + Drift'),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认清除'),
        content: const Text('此操作将删除所有记账数据，不可恢复。确定继续吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('功能即将推出')),
              );
            },
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('确认清除'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.outline,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CurrencyChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withAlpha(25)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}
