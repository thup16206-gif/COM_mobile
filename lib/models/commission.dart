import 'dart:convert';
import '../core/constants.dart';
import '../core/formatters.dart';

class Commission {
  final int? id;
  final String code;
  final String title;
  final int customerId;
  final String customerName;
  final String customerContact;
  final String artworkType;
  final String brief;
  final int price;
  final int deposit; // tiền cọc dự kiến
  final int received; // tổng tiền đã nhận (tính từ bảng payments)
  final DateTime receivedDate;
  final DateTime deadline;
  final CommissionStatus status;
  final String notes;
  final List<String> referenceImages;
  final int revisionLimit;
  final int revisionUsed;
  final int doneSteps;
  final int totalSteps;

  const Commission({
    this.id,
    this.code = '',
    required this.title,
    this.customerId = 0,
    required this.customerName,
    this.customerContact = '',
    this.artworkType = 'Illustration',
    this.brief = '',
    required this.price,
    this.deposit = 0,
    this.received = 0,
    required this.receivedDate,
    required this.deadline,
    required this.status,
    this.notes = '',
    this.referenceImages = const [],
    this.revisionLimit = 2,
    this.revisionUsed = 0,
    this.doneSteps = 0,
    this.totalSteps = 0,
  });

  int get remaining => (price - received) < 0 ? 0 : price - received;
  double get progress => totalSteps == 0 ? 0 : doneSteps / totalSteps;

  /// Số ngày còn lại tới deadline (âm = đã quá hạn).
  int get daysLeft => deadline.difference(dateOnly(DateTime.now())).inDays;
  bool get isOverdue => status.isActive && daysLeft < 0;

  Map<String, Object?> toMap() => {
        'id': id,
        'code': code,
        'title': title,
        'customer_id': customerId,
        'artwork_type': artworkType,
        'brief': brief,
        'price': price,
        'deposit': deposit,
        'received_date': dbDate(receivedDate),
        'deadline': dbDate(deadline),
        'status': status.key,
        'notes': notes,
        'reference_images': jsonEncode(referenceImages),
        'revision_limit': revisionLimit,
        'revision_used': revisionUsed,
      };

  factory Commission.fromMap(Map<String, Object?> m) {
    List<String> images = [];
    try {
      images = (jsonDecode((m['reference_images'] as String?) ?? '[]') as List)
          .map((e) => e.toString())
          .toList();
    } catch (_) {}
    return Commission(
      id: m['id'] as int?,
      code: (m['code'] as String?) ?? '',
      title: m['title'] as String,
      customerId: m['customer_id'] as int,
      customerName: (m['customer_name'] as String?) ?? '',
      customerContact: (m['customer_contact'] as String?) ?? '',
      artworkType: (m['artwork_type'] as String?) ?? 'Illustration',
      brief: (m['brief'] as String?) ?? '',
      price: m['price'] as int,
      deposit: m['deposit'] as int,
      received: (m['received'] as int?) ?? 0,
      receivedDate: DateTime.parse(m['received_date'] as String),
      deadline: DateTime.parse(m['deadline'] as String),
      status: CommissionStatus.fromKey(m['status'] as String),
      notes: (m['notes'] as String?) ?? '',
      referenceImages: images,
      revisionLimit: (m['revision_limit'] as int?) ?? 2,
      revisionUsed: (m['revision_used'] as int?) ?? 0,
      doneSteps: (m['done_steps'] as int?) ?? 0,
      totalSteps: (m['total_steps'] as int?) ?? 0,
    );
  }
}
