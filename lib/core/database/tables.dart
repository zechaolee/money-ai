/// Database table creation SQL statements.
abstract class TableDefs {
  static const createCategories = '''
    CREATE TABLE IF NOT EXISTS categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('expense', 'income')),
      color TEXT NOT NULL,
      sort_order INTEGER DEFAULT 0
    )
  ''';

  static const createTransactions = '''
    CREATE TABLE IF NOT EXISTS transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount REAL NOT NULL,
      category_id INTEGER NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('expense', 'income')),
      remark TEXT DEFAULT '',
      date TEXT NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY (category_id) REFERENCES categories(id)
    )
  ''';

  static const createTransactionDateIndex = '''
    CREATE INDEX IF NOT EXISTS idx_transactions_date
    ON transactions(date)
  ''';

  static const createTransactionCategoryIndex = '''
    CREATE INDEX IF NOT EXISTS idx_transactions_category
    ON transactions(category_id)
  ''';

  static const all = [
    createCategories,
    createTransactions,
    createTransactionDateIndex,
    createTransactionCategoryIndex,
  ];
}
