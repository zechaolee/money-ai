import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'tables.dart';
import 'default_categories.dart';

class AppDatabase {
  AppDatabase._();

  static Future<AppDatabase> create() async {
    final db = AppDatabase._();
    await db._open();
    return db;
  }

  late final DatabaseConnection _connection;
  late final SqlDb _db;

  Future<void> _open() async {
    // Initialize sqlite3 for Flutter
    await applySqlite3Wasm();
    sqlite3.loadSqlite3Lib();

    final appDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(appDir.path, 'money_ai.db');
    final db = Database(dbPath);
    _connection = DatabaseConnection(db);
    _db = db;

    // Enable WAL mode for better concurrency
    _db.execute('PRAGMA journal_mode=WAL');
    _db.execute('PRAGMA foreign_keys=ON');

    // Run migrations
    await _migrate();
  }

  Future<void> _migrate() async {
    for (final sql in TableDefs.all) {
      _db.execute(sql);
    }
    // Seed default categories if empty
    final count = _db.select('SELECT COUNT(*) as cnt FROM categories');
    if (count.isEmpty || count.first['cnt'] == 0) {
      for (final cat in defaultCategories) {
        _db.execute(
          'INSERT INTO categories (name, icon, type, color, sort_order) VALUES (?, ?, ?, ?, ?)',
          [cat.$1, cat.$2, cat.$3, cat.$4, cat.$5],
        );
      }
    }
  }

  SqlDb get db => _db;

  DatabaseConnection get connection => _connection;
}
