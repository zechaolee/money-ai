import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database/database.dart';
import 'database/daos.dart';

// ── Database ──

final databaseProvider = FutureProvider<AppDatabase>((ref) {
  return AppDatabase.create();
});

// ── Month State ──

final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

// ── Categories ──

final categoryListProvider = FutureProvider<List<CategoryData>>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return db.categoryDao.getAll();
});

final expenseCategoriesProvider = FutureProvider<List<CategoryData>>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return db.categoryDao.getByType('expense');
});

final incomeCategoriesProvider = FutureProvider<List<CategoryData>>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return db.categoryDao.getByType('income');
});

// ── Transactions ──

final monthlyTransactionsProvider =
    FutureProvider<List<TransactionWithCategory>>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final month = ref.watch(selectedMonthProvider);
  final ym = DateFormat('yyyy-MM').format(month);
  return db.transactionDao.getByMonthWithCategory(ym);
});

final todayTransactionsProvider =
    FutureProvider<List<TransactionWithCategory>>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
  return db.transactionDao.getByDateWithCategory(today);
});

// ── Monthly Summary ──

final monthlySummaryProvider =
    FutureProvider<({double income, double expense, double balance})>((ref) async {
  final month = ref.watch(selectedMonthProvider);
  final db = await ref.watch(databaseProvider.future);
  final ym = DateFormat('yyyy-MM').format(month);
  final income = db.transactionDao.getTotalByType(ym, 'income');
  final expense = db.transactionDao.getTotalByType(ym, 'expense');
  return (income: income, expense: expense, balance: income - expense);
});

// ── Monthly Stats ──

final monthlyStatsProvider = FutureProvider<List<CategoryStat>>((ref) async {
  final month = ref.watch(selectedMonthProvider);
  final db = await ref.watch(databaseProvider.future);
  final ym = DateFormat('yyyy-MM').format(month);
  return db.transactionDao.getCategoryStats(ym);
});

// ── Settings ──

class SettingsState {
  final double monthlyBudget;
  final String currencySymbol;
  final bool aiSmartCategory;
  final bool aiVoiceInput;

  const SettingsState({
    this.monthlyBudget = 0,
    this.currencySymbol = '¥',
    this.aiSmartCategory = true,
    this.aiVoiceInput = false,
  });

  SettingsState copyWith({
    double? monthlyBudget,
    String? currencySymbol,
    bool? aiSmartCategory,
    bool? aiVoiceInput,
  }) {
    return SettingsState(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      aiSmartCategory: aiSmartCategory ?? this.aiSmartCategory,
      aiVoiceInput: aiVoiceInput ?? this.aiVoiceInput,
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = SettingsState(
      monthlyBudget: prefs.getDouble('monthlyBudget') ?? 0,
      currencySymbol: prefs.getString('currencySymbol') ?? '¥',
      aiSmartCategory: prefs.getBool('aiSmartCategory') ?? true,
      aiVoiceInput: prefs.getBool('aiVoiceInput') ?? false,
    );
  }

  Future<void> setBudget(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthlyBudget', value);
    state = state.copyWith(monthlyBudget: value);
  }

  Future<void> setCurrency(String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currencySymbol', symbol);
    state = state.copyWith(currencySymbol: symbol);
  }

  Future<void> toggleSmartCategory(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('aiSmartCategory', value);
    state = state.copyWith(aiSmartCategory: value);
  }

  Future<void> toggleVoiceInput(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('aiVoiceInput', value);
    state = state.copyWith(aiVoiceInput: value);
  }
}
