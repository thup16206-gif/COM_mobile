import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/constants.dart';
import '../data/commission_repository.dart';
import '../models/commission.dart';
import '../models/payment.dart';
import '../services/notification_service.dart';

/// Giữ dữ liệu trong bộ nhớ và báo cho UI vẽ lại khi có thay đổi.
/// Mọi thao tác ghi đều đi qua repository (SQLite) rồi load lại.
class CommissionProvider extends ChangeNotifier {
  final _repo = CommissionRepository();
  CommissionRepository get repo => _repo;

  List<Commission> all = [];
  List<Payment> payments = [];
  List<String> artworkTypes = [];
  bool loading = true;

  String query = '';
  CommissionStatus? statusFilter; // null = tất cả
  String? typeFilter; // null = mọi loại

  Future<void> load() async {
    all = await _repo.list();
    payments = await _repo.allPayments();
    artworkTypes = await _repo.artworkTypes();
    loading = false;
    notifyListeners();
    // Đặt lại lời nhắc deadline theo dữ liệu mới nhất.
    unawaited(NotificationService.instance.syncAll(all));
  }

  Future<int> add(Commission c) async {
    final id = await _repo.create(c);
    await load();
    return id;
  }

  Future<void> update(Commission c) async {
    await _repo.update(c);
    await load();
  }

  Future<void> remove(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> addArtworkType(String name) async {
    await _repo.addArtworkType(name);
    artworkTypes = await _repo.artworkTypes();
    notifyListeners();
  }

  Future<void> deleteArtworkType(String name) async {
    await _repo.deleteArtworkType(name);
    artworkTypes = await _repo.artworkTypes();
    notifyListeners();
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setTypeFilter(String? t) {
    typeFilter = t;
    notifyListeners();
  }

  /// Các loại để lọc: danh sách loại hiện có + loại đã xóa nhưng vẫn còn đơn đang dùng.
  List<String> get filterTypes {
    final list = [...artworkTypes];
    for (final c in all) {
      if (c.artworkType.isNotEmpty && !list.contains(c.artworkType)) {
        list.add(c.artworkType);
      }
    }
    return list;
  }

  void setStatusFilter(CommissionStatus? s) {
    statusFilter = s;
    notifyListeners();
  }

  Commission? byId(int id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  // ---------- Danh sách đã lọc / tìm kiếm ----------
  List<Commission> get filtered {
    final q = query.trim().toLowerCase();
    return all.where((c) {
      if (statusFilter != null && c.status != statusFilter) return false;
      if (typeFilter != null && c.artworkType != typeFilter) return false;
      if (q.isEmpty) return true;
      return c.title.toLowerCase().contains(q) ||
          c.customerName.toLowerCase().contains(q) ||
          c.code.toLowerCase().contains(q);
    }).toList();
  }

  // ---------- Số liệu cho Dashboard ----------
  int get total => all.length;
  int countOf(CommissionStatus s) => all.where((c) => c.status == s).length;
  int get inProgressCount => countOf(CommissionStatus.inProgress);
  int get completedCount => countOf(CommissionStatus.completed);
  int get pendingCount =>
      countOf(CommissionStatus.newRequest) +
      countOf(CommissionStatus.waitingDeposit);
  int get activeCount => all.where((c) => c.status.isActive).length;

  /// Đơn còn xử lý, sắp xếp theo deadline gần nhất (kể cả đã quá hạn lên đầu).
  List<Commission> get byDeadline {
    final list = all.where((c) => c.status.isActive).toList();
    list.sort((a, b) => a.deadline.compareTo(b.deadline));
    return list;
  }

  List<Commission> get recent {
    final list = [...all];
    list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    return list.take(5).toList();
  }

  // ---------- Số liệu thu nhập ----------
  int get totalReceived => payments.fold(0, (s, p) => s + p.amount);

  int get totalRevenue => all
      .where((c) => c.status != CommissionStatus.cancelled)
      .fold(0, (s, c) => s + c.price);

  int get totalDue => all
      .where((c) => c.status != CommissionStatus.cancelled)
      .fold(0, (s, c) => s + c.remaining);

  int get monthReceived {
    final now = DateTime.now();
    return payments
        .where((p) => p.paidAt.year == now.year && p.paidAt.month == now.month)
        .fold(0, (s, p) => s + p.amount);
  }
}
