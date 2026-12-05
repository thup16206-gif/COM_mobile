import 'package:flutter/material.dart';
import 'app_theme.dart';

/// 6 trạng thái của commission. `key` là giá trị lưu trong SQLite,
/// `label` là chữ hiển thị trên giao diện.
enum CommissionStatus {
  newRequest('New Request', 'Yêu cầu mới', Color(0xFFEAF2FF), Color(0xFF3B6FD4)),
  waitingDeposit('Waiting for Deposit', 'Chờ cọc', Color(0xFFFFF4E0), Color(0xFFB7791F)),
  inProgress('In Progress', 'Đang vẽ', kPalePurple, kPurple),
  waitingApproval('Waiting for Approval', 'Chờ duyệt', Color(0xFFFDEBF3), Color(0xFFC2477A)),
  completed('Completed', 'Hoàn thành', Color(0xFFE6F6EC), kSuccess),
  cancelled('Cancelled', 'Đã hủy', Color(0xFFEEEEEE), Color(0xFF777777));

  const CommissionStatus(this.key, this.label, this.background, this.foreground);
  final String key;
  final String label;
  final Color background;
  final Color foreground;

  static CommissionStatus fromKey(String key) =>
      CommissionStatus.values.firstWhere((s) => s.key == key,
          orElse: () => CommissionStatus.newRequest);

  /// Đơn còn đang xử lý (chưa xong, chưa hủy).
  bool get isActive =>
      this != CommissionStatus.completed && this != CommissionStatus.cancelled;
}

/// 4 bước tiến độ mặc định của mỗi commission.
const kProgressSteps = ['Sketch', 'Lineart', 'Coloring', 'Final Artwork'];

const kArtworkTypes = [
  'Illustration',
  'Character design',
  'Chibi',
  'Avatar / Icon',
  'Background',
  'Khác',
];

/// Loại khoản thanh toán.
const kPaymentTypes = {
  'deposit': 'Tiền cọc',
  'partial': 'Thanh toán một phần',
  'final': 'Thanh toán cuối',
};
