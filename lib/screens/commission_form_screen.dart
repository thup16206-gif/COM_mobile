import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/commission.dart';
import '../providers/commission_provider.dart';
import '../widgets/artwork_type_sheet.dart';

/// Dùng cho cả "Tạo đơn mới" (editing == null) và "Sửa đơn".
class CommissionFormScreen extends StatefulWidget {
  final Commission? editing;
  const CommissionFormScreen({super.key, this.editing});

  @override
  State<CommissionFormScreen> createState() => _CommissionFormScreenState();
}

class _CommissionFormScreenState extends State<CommissionFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _customer;
  late final TextEditingController _contact;
  late final TextEditingController _brief;
  late final TextEditingController _price;
  late final TextEditingController _deposit;
  late final TextEditingController _notes;
  late final TextEditingController _revisions;
  late DateTime _receivedDate;
  late DateTime _deadline;
  late CommissionStatus _status;
  late String _artworkType;
  bool _saving = false;

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.editing;
    _title = TextEditingController(text: c?.title ?? '');
    _customer = TextEditingController(text: c?.customerName ?? '');
    _contact = TextEditingController(text: c?.customerContact ?? '');
    _brief = TextEditingController(text: c?.brief ?? '');
    _price = TextEditingController(text: c == null ? '' : '${c.price}');
    _deposit = TextEditingController(text: c == null ? '' : '${c.deposit}');
    _notes = TextEditingController(text: c?.notes ?? '');
    _revisions =
        TextEditingController(text: c == null ? '2' : '${c.revisionLimit}');
    _receivedDate = c?.receivedDate ?? dateOnly(DateTime.now());
    _deadline =
        c?.deadline ?? dateOnly(DateTime.now().add(const Duration(days: 14)));
    _status = c?.status ?? CommissionStatus.newRequest;
    final types = context.read<CommissionProvider>().artworkTypes;
    _artworkType = (c != null && c.artworkType.isNotEmpty)
        ? c.artworkType
        : (types.isNotEmpty ? types.first : 'Illustration');
  }

  @override
  void dispose() {
    for (final t in [
      _title, _customer, _contact, _brief, _price, _deposit, _notes, _revisions
    ]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool deadline}) async {
    final initial = deadline ? _deadline : _receivedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (deadline) {
        _deadline = dateOnly(picked);
      } else {
        _receivedDate = dateOnly(picked);
      }
    });
  }

  Future<void> _save() async {
    if (_customer.text.trim().isEmpty || _title.text.trim().isEmpty) {
      _form.currentState!.validate();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Vui lòng nhập tên đơn và tên khách hàng')));
      return;
    }
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      Scrollable.ensureVisible(invalid.first.context,
          alignment: 0.1, duration: const Duration(milliseconds: 300));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Vui lòng điền đủ các trường bắt buộc (*)')));
      return;
    }
    if (_deadline.isBefore(_receivedDate)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Deadline không được trước ngày nhận đơn')));
      return;
    }
    setState(() => _saving = true);
    final provider = context.read<CommissionProvider>();
    final old = widget.editing;
    final c = Commission(
      id: old?.id,
      code: old?.code ?? '',
      title: _title.text.trim(),
      customerName: _customer.text.trim(),
      customerContact: _contact.text.trim(),
      artworkType: _artworkType,
      brief: _brief.text.trim(),
      price: parseMoney(_price.text),
      deposit: parseMoney(_deposit.text),
      receivedDate: _receivedDate,
      deadline: _deadline,
      status: _status,
      notes: _notes.text.trim(),
      referenceImages: old?.referenceImages ?? const [],
      revisionLimit: int.tryParse(_revisions.text.trim()) ?? 2,
      revisionUsed: old?.revisionUsed ?? 0,
    );
    try {
      if (_isEdit) {
        await provider.update(c);
      } else {
        await provider.add(c);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Đã lưu thay đổi' : 'Đã tạo đơn mới')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Không lưu được: $e')));
    }
  }

  Future<void> _manageTypes() async {
    await showArtworkTypeSheet(context);
    if (!mounted) return;
    // Nếu loại đang chọn vừa bị xóa thì chọn lại loại đầu tiên.
    final types = context.read<CommissionProvider>().artworkTypes;
    if (types.isNotEmpty && !types.contains(_artworkType)) {
      setState(() => _artworkType = types.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeItems = [...context.watch<CommissionProvider>().artworkTypes];
    if (!typeItems.contains(_artworkType)) typeItems.add(_artworkType);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Sửa đơn' : 'Tạo đơn mới',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: kPurple)),
          ),
        ],
      ),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _label('Tên đơn *'),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Nhập tên commission'),
              validator: _required('Vui lòng nhập tên đơn'),
            ),
            _label('Tên khách *'),
            TextFormField(
              controller: _customer,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Nhập tên khách hàng'),
              validator: _required('Vui lòng nhập tên khách hàng'),
            ),
            _label('Liên hệ khách (email, Discord...)'),
            TextFormField(
              controller: _contact,
              decoration: const InputDecoration(hintText: 'Không bắt buộc'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(children: [
                const Expanded(
                  child: Text('Loại artwork',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kTextDark)),
                ),
                TextButton.icon(
                  onPressed: _manageTypes,
                  icon: const Icon(Icons.tune, size: 16),
                  label: const Text('Thêm / xóa loại',
                      style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                      foregroundColor: kPurple,
                      visualDensity: VisualDensity.compact),
                ),
              ]),
            ),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: _artworkType,
              items: typeItems
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _artworkType = v ?? _artworkType),
            ),
            _label('Brief'),
            TextFormField(
              controller: _brief,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  hintText: 'Mô tả yêu cầu, ý tưởng và sản phẩm cần giao...'),
            ),
            _label('Giá trị đơn *'),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: 'Nhập giá trị đơn', suffixText: 'VND'),
              validator: (v) {
                final n = parseMoney(v ?? '');
                if (n <= 0) return 'Giá trị đơn phải lớn hơn 0';
                return null;
              },
            ),
            _label('Tiền cọc dự nhận (có thể là 0)'),
            TextFormField(
              controller: _deposit,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: 'Nhập tiền cọc', suffixText: 'VND'),
              validator: (v) {
                final d = parseMoney(v ?? '');
                final price = parseMoney(_price.text);
                if (d > price) return 'Tiền cọc không được lớn hơn giá trị đơn';
                return null;
              },
            ),
            _label('Ngày nhận đơn'),
            _dateField(formatDate(_receivedDate), () => _pickDate(deadline: false)),
            _label('Deadline *'),
            _dateField(formatDate(_deadline), () => _pickDate(deadline: true)),
            _label('Trạng thái'),
            DropdownButtonFormField<CommissionStatus>(
              // ignore: deprecated_member_use
              value: _status,
              items: CommissionStatus.values
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v ?? _status),
            ),
            _label('Số lượt chỉnh sửa miễn phí'),
            TextFormField(
              controller: _revisions,
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n < 0) return 'Nhập số từ 0 trở lên';
                return null;
              },
            ),
            _label('Ghi chú'),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Không bắt buộc'),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEdit ? 'Lưu thay đổi' : 'Tạo đơn'),
            ),
          ],
        ),
        ),
      ),
    );
  }

  String? Function(String?) _required(String msg) =>
      (v) => (v == null || v.trim().isEmpty) ? msg : null;

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: kTextDark)),
      );

  Widget _dateField(String text, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: InputDecorator(
          decoration: const InputDecoration(
              suffixIcon:
                  Icon(Icons.calendar_today_outlined, size: 18, color: kPurple)),
          child: Text(text),
        ),
      );
}
