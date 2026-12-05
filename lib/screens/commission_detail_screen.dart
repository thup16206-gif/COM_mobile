import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/commission.dart';
import '../models/payment.dart';
import '../models/progress_step.dart';
import '../providers/commission_provider.dart';
import '../widgets/common.dart';
import 'commission_form_screen.dart';

class CommissionDetailScreen extends StatefulWidget {
  final int commissionId;
  const CommissionDetailScreen({super.key, required this.commissionId});

  @override
  State<CommissionDetailScreen> createState() => _CommissionDetailScreenState();
}

class _CommissionDetailScreenState extends State<CommissionDetailScreen> {
  List<ProgressStep> _steps = [];
  List<Payment> _payments = [];

  @override
  void initState() {
    super.initState();
    _loadExtras();
  }

  Future<void> _loadExtras() async {
    final repo = context.read<CommissionProvider>().repo;
    final steps = await repo.steps(widget.commissionId);
    final payments = await repo.paymentsOf(widget.commissionId);
    if (!mounted) return;
    setState(() {
      _steps = steps;
      _payments = payments;
    });
  }

  /// Sau mỗi thay đổi: tải lại provider (cập nhật % tiến độ, tiền đã nhận) và phần phụ.
  Future<void> _refreshAll() async {
    await context.read<CommissionProvider>().load();
    await _loadExtras();
  }

  Future<void> _confirmDelete(Commission c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa commission?'),
        content: Text(
            'Đơn "${c.title}" cùng tiến độ và lịch sử thanh toán sẽ bị xóa vĩnh viễn, không thể khôi phục.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xóa', style: TextStyle(color: kDanger))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final provider = context.read<CommissionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await provider.remove(c.id!);
    nav.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Đã xóa đơn')));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommissionProvider>().byId(widget.commissionId);
    if (c == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const EmptyState('Không tìm thấy đơn này'));
    }
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chi tiết đơn',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          actions: [
            IconButton(
              tooltip: 'Sửa',
              icon: const Icon(Icons.edit_outlined, color: kPurple),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CommissionFormScreen(editing: c))),
            ),
            IconButton(
              tooltip: 'Xóa',
              icon: const Icon(Icons.delete_outline, color: kDanger),
              onPressed: () => _confirmDelete(c),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Flexible(
                      child: Text('${c.code}  ·  ${c.customerName}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: kTextGrey, fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(c.status),
                  ]),
                ],
              ),
            ),
            const TabBar(
              labelColor: kPurple,
              unselectedLabelColor: kTextGrey,
              indicatorColor: kPurple,
              dividerColor: kBorder,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: [Tab(text: 'Brief'), Tab(text: 'Tiến độ'), Tab(text: 'Thanh toán')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _briefTab(c),
                  _progressTab(c),
                  _paymentTab(c),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Tab Brief ----------------
  Widget _briefTab(Commission c) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SoftCard(
            child: Column(children: [
              InfoRow('Khách hàng', c.customerName),
              if (c.customerContact.isNotEmpty)
                InfoRow('Liên hệ', c.customerContact),
              InfoRow('Loại artwork', c.artworkType),
              InfoRow('Ngày nhận', formatDate(c.receivedDate)),
              InfoRow(
                'Deadline',
                c.isOverdue
                    ? '${formatDate(c.deadline)} (quá ${-c.daysLeft} ngày)'
                    : formatDate(c.deadline),
                valueColor: c.isOverdue ? kDanger : null,
              ),
            ]),
          ),
          const SectionTitle('Brief của khách'),
          SoftCard(
            child: Text(
                c.brief.isEmpty ? 'Chưa có mô tả brief.' : c.brief,
                style: TextStyle(
                    height: 1.5,
                    fontSize: 13,
                    color: c.brief.isEmpty ? kTextGrey : kTextDark)),
          ),
          const SectionTitle('Giá & thanh toán'),
          SoftCard(
            child: Column(children: [
              InfoRow('Giá commission', formatMoney(c.price)),
              InfoRow('Tiền cọc dự nhận', formatMoney(c.deposit)),
              InfoRow('Đã nhận', formatMoney(c.received)),
              InfoRow('Còn lại', formatMoney(c.remaining),
                  valueColor: c.remaining > 0 ? kDanger : kSuccess),
            ]),
          ),
          const SectionTitle('Ghi chú'),
          SoftCard(
            child: Text(c.notes.isEmpty ? 'Không có ghi chú.' : c.notes,
                style: TextStyle(
                    height: 1.5,
                    fontSize: 13,
                    color: c.notes.isEmpty ? kTextGrey : kTextDark)),
          ),
          const SectionTitle('Ảnh tham khảo'),
          const SoftCard(
            child: EmptyState(
                'Tính năng đính kèm ảnh tham khảo sẽ được thêm ở giai đoạn sau.'),
          ),
        ],
      );

  // ---------------- Tab Tiến độ ----------------
  Widget _progressTab(Commission c) {
    final percent = (c.progress * 100).round();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Expanded(
                    child: Text('Tiến độ tổng',
                        style: TextStyle(fontWeight: FontWeight.w700))),
                Text('$percent%',
                    style: const TextStyle(
                        color: kPurple, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 10),
              ProgressLine(c.progress),
              const SizedBox(height: 6),
              Text('${c.doneSteps}/${c.totalSteps} bước hoàn thành',
                  style: const TextStyle(color: kTextGrey, fontSize: 12)),
            ],
          ),
        ),
        const SectionTitle('Các mốc tiến độ'),
        ..._steps.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SoftCard(
                color: s.isDone ? kPalePurple : Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: CheckboxListTile(
                  value: s.isDone,
                  activeColor: kPurple,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.only(right: 12),
                  title: Text(s.name,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          decoration:
                              s.isDone ? TextDecoration.lineThrough : null)),
                  subtitle: s.isDone && s.doneDate != null
                      ? Text('Xong ngày ${formatDate(s.doneDate!)}',
                          style: const TextStyle(fontSize: 12))
                      : null,
                  onChanged: (v) async {
                    // Tick bước i => bước 1..i đều xong; bỏ tick bước i => bước i..cuối chưa xong.
                    final index = _steps.indexOf(s);
                    final count = (v ?? false) ? index + 1 : index;
                    await context
                        .read<CommissionProvider>()
                        .repo
                        .setDoneCount(c.id!, count);
                    await _refreshAll();
                  },
                ),
              ),
            )),
        const SectionTitle('Lượt chỉnh sửa'),
        SoftCard(
          child: Row(children: [
            Expanded(
              child: Text(
                  'Đã dùng ${c.revisionUsed}/${c.revisionLimit} lượt',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            IconButton(
              onPressed: c.revisionUsed > 0
                  ? () => _setRevision(c, c.revisionUsed - 1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
              color: kPurple,
            ),
            IconButton(
              onPressed: () => _setRevision(c, c.revisionUsed + 1),
              icon: const Icon(Icons.add_circle_outline),
              color: kPurple,
            ),
          ]),
        ),
        if (c.revisionUsed > c.revisionLimit)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('Đã vượt số lượt chỉnh sửa miễn phí.',
                style: TextStyle(color: kDanger, fontSize: 12)),
          ),
      ],
    );
  }

  Future<void> _setRevision(Commission c, int value) async {
    await context
        .read<CommissionProvider>()
        .repo
        .setRevisionUsed(c.id!, value);
    await _refreshAll();
  }

  // ---------------- Tab Thanh toán ----------------
  Widget _paymentTab(Commission c) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SoftCard(
            color: kPalePurple,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Đã nhận',
                    style: TextStyle(color: kTextGrey, fontSize: 12)),
                const SizedBox(height: 4),
                Text(formatMoney(c.received),
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: kPurple)),
                const SizedBox(height: 10),
                Text('Tổng giá trị: ${formatMoney(c.price)}',
                    style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 2),
                Text('Còn phải thu: ${formatMoney(c.remaining)}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.remaining > 0 ? kDanger : kSuccess)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: c.remaining > 0 ? () => _addPayment(c) : null,
            icon: const Icon(Icons.add),
            label: Text(c.remaining > 0
                ? 'Ghi nhận thanh toán'
                : 'Đã thanh toán đủ'),
          ),
          const SectionTitle('Lịch sử thanh toán'),
          if (_payments.isEmpty)
            const SoftCard(child: EmptyState('Chưa có khoản thanh toán nào'))
          else
            ..._payments.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SoftCard(
                    child: Row(children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(kPaymentTypes[p.type] ?? p.type,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                p.note.isEmpty
                                    ? formatDateTime(p.paidAt)
                                    : '${formatDateTime(p.paidAt)}  ·  ${p.note}',
                                style: const TextStyle(
                                    color: kTextGrey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text('+${formatMoney(p.amount)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: kSuccess)),
                    ]),
                  ),
                )),
        ],
      );

  Future<void> _addPayment(Commission c) async {
    final amountCtrl = TextEditingController(
        text: c.received == 0 && c.deposit > 0
            ? '${c.deposit}'
            : '${c.remaining}');
    final noteCtrl = TextEditingController();
    String type = c.received == 0 ? 'deposit' : 'partial';
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Ghi nhận thanh toán'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Số tiền', suffixText: 'VND'),
                  validator: (v) {
                    final n = parseMoney(v ?? '');
                    if (n <= 0) return 'Số tiền phải lớn hơn 0';
                    if (n > c.remaining) {
                      return 'Vượt quá số còn phải thu (${formatMoney(c.remaining)})';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: type,
                  items: kPaymentTypes.entries
                      .map((e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setLocal(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Ghi chú'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy')),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
    final amount = parseMoney(amountCtrl.text);
    final note = noteCtrl.text.trim();
    if (saved != true || !mounted) return;
    await context
        .read<CommissionProvider>()
        .repo
        .addPayment(c.id!, amount, type, note);
    await _refreshAll();
  }
}
