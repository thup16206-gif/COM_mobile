import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../core/constants.dart';

/// Mở database SQLite và tạo 5 bảng: customers, commissions, progress, payments, artwork_types.
/// Dùng file mới `com_v2.db` nên không đụng tới dữ liệu thử của bản starter cũ.
class DatabaseHelper {
  DatabaseHelper._();
  static final instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'com_v2.db');
    return openDatabase(
      path,
      version: 2,
      // Bật khóa ngoại để ON DELETE CASCADE hoạt động.
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE customers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            contact TEXT NOT NULL DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE commissions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT NOT NULL UNIQUE,
            title TEXT NOT NULL,
            customer_id INTEGER NOT NULL,
            artwork_type TEXT NOT NULL DEFAULT 'Illustration',
            brief TEXT NOT NULL DEFAULT '',
            price INTEGER NOT NULL DEFAULT 0,
            deposit INTEGER NOT NULL DEFAULT 0,
            received_date TEXT NOT NULL,
            deadline TEXT NOT NULL,
            status TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            reference_images TEXT NOT NULL DEFAULT '[]',
            revision_limit INTEGER NOT NULL DEFAULT 2,
            revision_used INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY(customer_id) REFERENCES customers(id)
          )''');
        await db.execute('''
          CREATE TABLE progress(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            commission_id INTEGER NOT NULL,
            step TEXT NOT NULL,
            sort_order INTEGER NOT NULL,
            is_done INTEGER NOT NULL DEFAULT 0,
            done_date TEXT,
            FOREIGN KEY(commission_id) REFERENCES commissions(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE payments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            commission_id INTEGER NOT NULL,
            amount INTEGER NOT NULL,
            type TEXT NOT NULL,
            paid_at TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            FOREIGN KEY(commission_id) REFERENCES commissions(id) ON DELETE CASCADE
          )''');
        await db.execute('CREATE INDEX idx_progress_c ON progress(commission_id)');
        await db.execute('CREATE INDEX idx_payments_c ON payments(commission_id)');
        await _createArtworkTypes(db);
      },
      // Nâng cấp từ bản 1 lên 2: chỉ thêm bảng mới, giữ nguyên dữ liệu cũ.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createArtworkTypes(db);
      },
    );
  }

  /// Bảng loại commission do người dùng tự thêm / xóa. Có sẵn vài loại mặc định.
  Future<void> _createArtworkTypes(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS artwork_types(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE
      )''');
    for (final name in kArtworkTypes) {
      await db.insert('artwork_types', {'name': name},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }
}
