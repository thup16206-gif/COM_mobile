import 'package:sqflite/sqflite.dart';
import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/commission.dart';
import '../models/payment.dart';
import '../models/progress_step.dart';
import 'database_helper.dart';

/// Toàn bộ câu lệnh SQL nằm ở đây; UI không viết SQL trực tiếp.
class CommissionRepository {
  final _helper = DatabaseHelper.instance;

  // Lấy commission kèm tên khách, tổng đã nhận và số bước tiến độ đã xong.
  static const _selectSql = '''
    SELECT c.*, cu.name AS customer_name, cu.contact AS customer_contact,
      COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.commission_id = c.id), 0) AS received,
      (SELECT COUNT(*) FROM progress s WHERE s.commission_id = c.id AND s.is_done = 1) AS done_steps,
      (SELECT COUNT(*) FROM progress s WHERE s.commission_id = c.id) AS total_steps
    FROM commissions c
    JOIN customers cu ON cu.id = c.customer_id
  ''';

  Future<List<Commission>> list() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('$_selectSql ORDER BY c.deadline ASC, c.id DESC');
    return rows.map(Commission.fromMap).toList();
  }

  Future<int> _upsertCustomer(
      DatabaseExecutor db, String name, String contact) async {
    // Chốt chặn cuối cùng: dù UI có sót, DB vẫn không nhận tên khách trống.
    if (name.trim().isEmpty) {
      throw ArgumentError('Tên khách hàng không được để trống');
    }
    final found = await db.query('customers',
        where: 'name = ?', whereArgs: [name], limit: 1);
    if (found.isNotEmpty) {
      final id = found.first['id'] as int;
      if (contact.isNotEmpty) {
        await db.update('customers', {'contact': contact},
            where: 'id = ?', whereArgs: [id]);
      }
      return id;
    }
    return db.insert('customers', {'name': name, 'contact': contact});
  }

  Future<int> create(Commission c) async {
    if (c.title.trim().isEmpty) {
      throw ArgumentError('Tên đơn không được để trống');
    }
    final db = await _helper.database;
    return db.transaction((txn) async {
      final customerId =
          await _upsertCustomer(txn, c.customerName, c.customerContact);
      final map = c.toMap()
        ..remove('id')
        ..['customer_id'] = customerId
        ..['code'] = 'TMP-${DateTime.now().microsecondsSinceEpoch}';
      final id = await txn.insert('commissions', map);
      await txn.update('commissions', {'code': 'CM-${1000 + id}'},
          where: 'id = ?', whereArgs: [id]);
      for (var i = 0; i < kProgressSteps.length; i++) {
        await txn.insert('progress', {
          'commission_id': id,
          'step': kProgressSteps[i],
          'sort_order': i,
          'is_done': 0,
        });
      }
      return id;
    });
  }

  Future<void> update(Commission c) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final customerId =
          await _upsertCustomer(txn, c.customerName, c.customerContact);
      final map = c.toMap()
        ..remove('id')
        ..remove('code')
        ..['customer_id'] = customerId;
      await txn.update('commissions', map,
          where: 'id = ?', whereArgs: [c.id]);
    });
  }

  /// Xóa đơn; bảng progress và payments tự xóa theo (ON DELETE CASCADE).
  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete('commissions', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Tiến độ ----------
  Future<List<ProgressStep>> steps(int commissionId) async {
    final db = await _helper.database;
    final rows = await db.query('progress',
        where: 'commission_id = ?',
        whereArgs: [commissionId],
        orderBy: 'sort_order ASC');
    return rows.map(ProgressStep.fromMap).toList();
  }

  /// Đặt `count` bước đầu tiên là đã xong, các bước còn lại chưa xong.
  /// Tick bước 3 => count = 3 (bước 1, 2 tự xong). Bỏ tick bước 2 => count = 1.
  Future<void> setDoneCount(int commissionId, int count) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final rows = await txn.query('progress',
          where: 'commission_id = ?',
          whereArgs: [commissionId],
          orderBy: 'sort_order ASC');
      for (var i = 0; i < rows.length; i++) {
        final shouldBeDone = i < count;
        final isDone = (rows[i]['is_done'] as int) == 1;
        if (shouldBeDone == isDone) continue; // giữ nguyên ngày hoàn thành cũ
        await txn.update(
            'progress',
            {
              'is_done': shouldBeDone ? 1 : 0,
              'done_date': shouldBeDone ? dbDate(DateTime.now()) : null,
            },
            where: 'id = ?',
            whereArgs: [rows[i]['id']]);
      }
    });
  }

  Future<void> setRevisionUsed(int commissionId, int used) async {
    final db = await _helper.database;
    await db.update('commissions', {'revision_used': used},
        where: 'id = ?', whereArgs: [commissionId]);
  }

  // ---------- Thanh toán ----------
  Future<List<Payment>> paymentsOf(int commissionId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT p.* FROM payments p WHERE p.commission_id = ? ORDER BY p.paid_at DESC
    ''', [commissionId]);
    return rows.map(Payment.fromMap).toList();
  }

  Future<List<Payment>> allPayments() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT p.*, c.title, cu.name AS customer_name
      FROM payments p
      JOIN commissions c ON c.id = p.commission_id
      JOIN customers cu ON cu.id = c.customer_id
      ORDER BY p.paid_at DESC
    ''');
    return rows.map(Payment.fromMap).toList();
  }

  Future<void> addPayment(int commissionId, int amount, String type,
      String note) async {
    final db = await _helper.database;
    await db.insert('payments', {
      'commission_id': commissionId,
      'amount': amount,
      'type': type,
      'paid_at': DateTime.now().toIso8601String(),
      'note': note,
    });
  }

  // ---------- Loại commission ----------
  Future<List<String>> artworkTypes() async {
    final db = await _helper.database;
    final rows = await db.query('artwork_types', orderBy: 'id ASC');
    return rows.map((r) => r['name'] as String).toList();
  }

  Future<void> addArtworkType(String name) async {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError('Tên loại không được để trống');
    final db = await _helper.database;
    final exists = await db.query('artwork_types',
        where: 'name = ? COLLATE NOCASE', whereArgs: [n], limit: 1);
    if (exists.isNotEmpty) throw ArgumentError('Loại "$n" đã có rồi');
    await db.insert('artwork_types', {'name': n});
  }

  /// Xóa loại khỏi danh sách. Các đơn đã dùng loại này vẫn giữ nguyên tên loại.
  Future<void> deleteArtworkType(String name) async {
    final db = await _helper.database;
    final count = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM artwork_types')) ??
        0;
    if (count <= 1) throw StateError('Cần giữ lại ít nhất một loại');
    await db.delete('artwork_types', where: 'name = ?', whereArgs: [name]);
  }
}
