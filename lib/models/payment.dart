class Payment {
  final int id;
  final int commissionId;
  final int amount;
  final String type; // deposit | partial | final
  final DateTime paidAt;
  final String note;
  final String commissionTitle; // chỉ có khi lấy danh sách tổng
  final String customerName;

  const Payment({
    required this.id,
    required this.commissionId,
    required this.amount,
    required this.type,
    required this.paidAt,
    this.note = '',
    this.commissionTitle = '',
    this.customerName = '',
  });

  factory Payment.fromMap(Map<String, Object?> m) => Payment(
        id: m['id'] as int,
        commissionId: m['commission_id'] as int,
        amount: m['amount'] as int,
        type: m['type'] as String,
        paidAt: DateTime.parse(m['paid_at'] as String),
        note: (m['note'] as String?) ?? '',
        commissionTitle: (m['title'] as String?) ?? '',
        customerName: (m['customer_name'] as String?) ?? '',
      );
}
