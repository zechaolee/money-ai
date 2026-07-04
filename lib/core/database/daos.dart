import 'database.dart';

// ── Data classes ──

class CategoryData {
  final int id;
  final String name;
  final String icon;
  final String type;
  final String color;
  final int sortOrder;

  const CategoryData({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    required this.color,
    required this.sortOrder,
  });

  factory CategoryData.fromRow(Map<String, Object?> row) {
    return CategoryData(
      id: row['id'] as int,
      name: row['name'] as String,
      icon: row['icon'] as String,
      type: row['type'] as String,
      color: row['color'] as String,
      sortOrder: row['sort_order'] as int,
    );
  }
}

class TransactionData {
  final int id;
  final double amount;
  final int categoryId;
  final String type;
  final String remark;
  final String date;
  final String createdAt;

  const TransactionData({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.type,
    required this.remark,
    required this.date,
    required this.createdAt,
  });

  factory TransactionData.fromRow(Map<String, Object?> row) {
    return TransactionData(
      id: row['id'] as int,
      amount: (row['amount'] as num).toDouble(),
      categoryId: row['category_id'] as int,
      type: row['type'] as String,
      remark: row['remark'] as String,
      date: row['date'] as String,
      createdAt: row['created_at'] as String,
    );
  }
}

class TransactionWithCategory {
  final TransactionData transaction;
  final CategoryData category;

  const TransactionWithCategory({
    required this.transaction,
    required this.category,
  });
}

class CategoryStat {
  final int categoryId;
  final String name;
  final String icon;
  final String color;
  final double total;
  final double percentage;

  const CategoryStat({
    required this.categoryId,
    required this.name,
    required this.icon,
    required this.color,
    required this.total,
    required this.percentage,
  });
}

// ── DAO ──

class CategoryDao {
  final AppDatabase _db;
  CategoryDao(this._db);

  List<CategoryData> getAll() {
    final rows = _db.db.select(
      'SELECT * FROM categories ORDER BY sort_order',
    );
    return rows.map(CategoryData.fromRow).toList();
  }

  List<CategoryData> getByType(String type) {
    final rows = _db.db.select(
      'SELECT * FROM categories WHERE type = ? ORDER BY sort_order',
      [type],
    );
    return rows.map(CategoryData.fromRow).toList();
  }

  CategoryData? getById(int id) {
    final rows = _db.db.select(
      'SELECT * FROM categories WHERE id = ?',
      [id],
    );
    if (rows.isEmpty) return null;
    return CategoryData.fromRow(rows.first);
  }
}

class TransactionDao {
  final AppDatabase _db;
  TransactionDao(this._db);

  int insert({
    required double amount,
    required int categoryId,
    required String type,
    required String remark,
    required String date,
    required String createdAt,
  }) {
    _db.db.execute(
      '''INSERT INTO transactions (amount, category_id, type, remark, date, created_at)
         VALUES (?, ?, ?, ?, ?, ?)''',
      [amount, categoryId, type, remark, date, createdAt],
    );
    return _db.db.lastInsertRowId;
  }

  List<TransactionData> getByMonth(String yearMonth) {
    final rows = _db.db.select(
      "SELECT * FROM transactions WHERE date LIKE ? || '%' ORDER BY date DESC, created_at DESC",
      [yearMonth],
    );
    return rows.map(TransactionData.fromRow).toList();
  }

  List<TransactionData> getByDate(String date) {
    final rows = _db.db.select(
      'SELECT * FROM transactions WHERE date = ? ORDER BY created_at DESC',
      [date],
    );
    return rows.map(TransactionData.fromRow).toList();
  }

  List<TransactionWithCategory> getByMonthWithCategory(String yearMonth) {
    final rows = _db.db.select(
      '''SELECT t.*, c.name as cat_name, c.icon as cat_icon, c.color as cat_color
         FROM transactions t
         JOIN categories c ON t.category_id = c.id
         WHERE t.date LIKE ? || '%'
         ORDER BY t.date DESC, t.created_at DESC''',
      [yearMonth],
    );
    return rows.map((row) {
      final trans = TransactionData.fromRow(row);
      final cat = CategoryData(
        id: trans.categoryId,
        name: row['cat_name'] as String,
        icon: row['cat_icon'] as String,
        type: trans.type,
        color: row['cat_color'] as String,
        sortOrder: 0,
      );
      return TransactionWithCategory(transaction: trans, category: cat);
    }).toList();
  }

  List<TransactionWithCategory> getByDateWithCategory(String date) {
    final rows = _db.db.select(
      '''SELECT t.*, c.name as cat_name, c.icon as cat_icon, c.color as cat_color
         FROM transactions t
         JOIN categories c ON t.category_id = c.id
         WHERE t.date = ?
         ORDER BY t.created_at DESC''',
      [date],
    );
    return rows.map((row) {
      final trans = TransactionData.fromRow(row);
      final cat = CategoryData(
        id: trans.categoryId,
        name: row['cat_name'] as String,
        icon: row['cat_icon'] as String,
        type: trans.type,
        color: row['cat_color'] as String,
        sortOrder: 0,
      );
      return TransactionWithCategory(transaction: trans, category: cat);
    }).toList();
  }

  List<CategoryStat> getCategoryStats(String yearMonth) {
    final rows = _db.db.select(
      '''SELECT c.id, c.name, c.icon, c.color,
                COALESCE(SUM(t.amount), 0) as total
         FROM categories c
         LEFT JOIN transactions t ON c.id = t.category_id
           AND t.date LIKE ? || '%'
           AND t.type = 'expense'
         WHERE c.type = 'expense'
         GROUP BY c.id
         ORDER BY total DESC''',
      [yearMonth],
    );

    final allTotal = rows.fold<double>(
      0,
      (sum, row) => sum + (row['total'] as num).toDouble(),
    );

    return rows.map((row) {
      final total = (row['total'] as num).toDouble();
      return CategoryStat(
        categoryId: row['id'] as int,
        name: row['name'] as String,
        icon: row['icon'] as String,
        color: row['color'] as String,
        total: total,
        percentage: allTotal > 0 ? (total / allTotal * 100) : 0,
      );
    }).toList();
  }

  double getTotalByType(String yearMonth, String type) {
    final rows = _db.db.select(
      "SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE date LIKE ? || '%' AND type = ?",
      [yearMonth, type],
    );
    return (rows.first['total'] as num).toDouble();
  }

  List<Map<String, Object?>> getDailyTotals(String yearMonth) {
    return _db.db.select(
      "SELECT date, SUM(amount) as total FROM transactions WHERE date LIKE ? || '%' AND type = 'expense' GROUP BY date ORDER BY date",
      [yearMonth],
    );
  }
}
