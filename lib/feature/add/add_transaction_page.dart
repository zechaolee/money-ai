import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/ai/category_matcher.dart';
import '../../core/database/daos.dart';
import '../../core/providers.dart';
import 'widgets/type_toggle.dart';
import 'widgets/amount_keyboard.dart';
import 'widgets/category_picker.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  const AddTransactionPage({super.key});

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  // Form state
  String _type = 'expense';
  String _amount = '0';
  int? _selectedCategoryId;
  final _remarkController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _saving = false;

  // AI suggestion
  ({String categoryName, String confidence})? _aiSuggestion;
  int? _suggestedCategoryId;

  @override
  void initState() {
    super.initState();
    _remarkController.addListener(_onRemarkChanged);
  }

  @override
  void dispose() {
    _remarkController.removeListener(_onRemarkChanged);
    _remarkController.dispose();
    super.dispose();
  }

  void _onRemarkChanged() {
    final remark = _remarkController.text;
    final settings = ref.read(settingsProvider);

    if (!settings.aiSmartCategory) {
      if (_aiSuggestion != null) {
        setState(() {
          _aiSuggestion = null;
          _suggestedCategoryId = null;
        });
      }
      return;
    }

    final match = CategoryMatcher.match(remark);

    setState(() {
      _aiSuggestion = match;
      _suggestedCategoryId = null;

      if (match != null) {
        // Find matching category id from current type's categories
        final categoriesAsync = ref.read(
          _type == 'expense' ? expenseCategoriesProvider : incomeCategoriesProvider,
        );
        categoriesAsync.whenData((categories) {
          for (final cat in categories) {
            if (cat.name == match.categoryName) {
              setState(() => _suggestedCategoryId = cat.id);
              // Auto-select if high confidence and user hasn't manually selected
              if (match.confidence == 'high' && _selectedCategoryId == null) {
                _selectedCategoryId = cat.id;
              }
              break;
            }
          }
        });
      }
    });
  }

  void _onTypeChanged(String type) {
    setState(() {
      _type = type;
      _selectedCategoryId = null;
      _suggestedCategoryId = null;
    });
    // Re-trigger remark matching for new type
    _onRemarkChanged();
  }

  void _onAmountChanged(String amount) {
    setState(() => _amount = amount);
  }

  void _onCategorySelected(int categoryId) {
    setState(() => _selectedCategoryId = categoryId);
  }

  double get _parsedAmount {
    final value = double.tryParse(_amount);
    return value ?? 0;
  }

  Future<void> _save() async {
    final amount = _parsedAmount;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入金额'), duration: Duration(seconds: 2)),
      );
      return;
    }
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择分类'), duration: Duration(seconds: 2)),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final dbAsync = ref.read(databaseProvider);
      final db = await dbAsync.future;

      db.transactionDao.insert(
        amount: amount,
        categoryId: _selectedCategoryId!,
        type: _type,
        remark: _remarkController.text.trim(),
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        createdAt: DateTime.now().toIso8601String(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('记账成功'),
            duration: Duration(seconds: 1),
          ),
        );

        ref.invalidate(monthlyTransactionsProvider);
        ref.invalidate(monthlySummaryProvider);
        ref.invalidate(todayTransactionsProvider);
        ref.invalidate(monthlyStatsProvider);

        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e'), duration: const Duration(seconds: 2)),
        );
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('zh'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('记一笔'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            TypeToggle(
              selectedType: _type,
              onChanged: _onTypeChanged,
            ),
            const SizedBox(height: 8),

            // Amount display
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
              child: Text(
                '¥ $_amount',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 36,
                    ),
              ),
            ),

            const Spacer(),

            // AI suggestion hint
            if (settings.aiSmartCategory && _aiSuggestion != null) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _aiSuggestion!.confidence == 'high'
                      ? Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withAlpha(80)
                      : Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withAlpha(60),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'AI 推荐: ${_aiSuggestion!.categoryName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Category picker
            SizedBox(
              height: 220,
              child: CategoryPicker(
                type: _type,
                selectedId: _selectedCategoryId,
                suggestedId: _suggestedCategoryId,
                onSelected: _onCategorySelected,
              ),
            ),

            const SizedBox(height: 12),

            // Remark + Date row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _remarkController,
                      decoration: const InputDecoration(
                        hintText: '备注（输入关键词自动推荐分类）',
                        prefixIcon: Icon(Icons.edit_note, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat('MM/dd').format(_selectedDate),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.calendar_today, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Save button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('保存', style: TextStyle(fontSize: 18)),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Amount keyboard
            AmountKeyboard(
              amount: _amount,
              onChanged: _onAmountChanged,
            ),
          ],
        ),
      ),
    );
  }
}
