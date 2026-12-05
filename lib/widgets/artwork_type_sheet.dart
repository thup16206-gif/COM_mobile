import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/commission_provider.dart';

/// Bảng trượt từ dưới lên để thêm / xóa tên loại commission.
Future<void> showArtworkTypeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => const _ArtworkTypeSheet(),
  );
}

class _ArtworkTypeSheet extends StatefulWidget {
  const _ArtworkTypeSheet();

  @override
  State<_ArtworkTypeSheet> createState() => _ArtworkTypeSheetState();
}

class _ArtworkTypeSheetState extends State<_ArtworkTypeSheet> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _message(Object e) {
    if (e is ArgumentError) return '${e.message}';
    if (e is StateError) return e.message;
    return '$e';
  }

  Future<void> _add() async {
    final provider = context.read<CommissionProvider>();
    try {
      await provider.addArtworkType(_ctrl.text);
      if (!mounted) return;
      _ctrl.clear();
      setState(() => _error = null);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _message(e));
    }
  }

  Future<void> _delete(String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa loại này?'),
        content: Text(
            'Loại "$name" sẽ biến mất khỏi danh sách. Các đơn đã dùng loại này vẫn giữ nguyên tên loại.'),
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
    try {
      await provider.deleteArtworkType(name);
      if (!mounted) return;
      setState(() => _error = null);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final types = context.watch<CommissionProvider>().artworkTypes;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          18, 18, 18, 18 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Loại commission',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _add(),
                  decoration: InputDecoration(
                    hintText: 'Nhập tên loại mới',
                    errorText: _error,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _add,
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14)),
                child: const Text('Thêm'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView(
              shrinkWrap: true,
              children: types
                  .map((t) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(t),
                        trailing: IconButton(
                          tooltip: 'Xóa',
                          icon: const Icon(Icons.delete_outline,
                              color: kDanger),
                          onPressed: () => _delete(t),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
