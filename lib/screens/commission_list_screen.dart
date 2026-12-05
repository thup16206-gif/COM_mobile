import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../providers/commission_provider.dart';
import '../widgets/commission_card.dart';
import '../widgets/common.dart';

class CommissionListScreen extends StatelessWidget {
  final VoidCallback onCreate;
  const CommissionListScreen({super.key, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CommissionProvider>();
    final list = p.filtered;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenTitle('Commission',
                  subtitle:
                      '${p.total} đơn  ·  ${p.activeCount} đang mở'),
              const SizedBox(height: 12),
              TextField(
                onChanged: p.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên đơn, khách hàng hoặc mã đơn',
                  prefixIcon: Icon(Icons.search, color: kTextGrey),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              _chip(p, 'Tất cả', null),
              ...CommissionStatus.values.map((s) => _chip(p, s.label, s)),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              _typeChip(p, 'Mọi loại', null),
              ...p.filterTypes.map((t) => _typeChip(p, t, t)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
          child: OutlinedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tạo đơn'),
            style: OutlinedButton.styleFrom(
              foregroundColor: kPurple,
              minimumSize: const Size.fromHeight(44),
              side: const BorderSide(color: kBorder),
              backgroundColor: kPalePurple,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        Expanded(
          child: p.loading
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? EmptyState(p.all.isEmpty
                      ? 'Chưa có commission nào.\nNhấn "Tạo đơn" để bắt đầu.'
                      : 'Không tìm thấy đơn phù hợp.')
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                      children: list.map(CommissionCard.new).toList(),
                    ),
        ),
      ],
    );
  }

  Widget _chip(CommissionProvider p, String label, CommissionStatus? s) {
    final selected = p.statusFilter == s;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        onSelected: (_) => p.setStatusFilter(s),
        selectedColor: kPalePurple,
        backgroundColor: Colors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
            color: selected ? kPurple : kTextGrey,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
        side: BorderSide(color: selected ? kPurple : kBorder),
      ),
    );
  }

  Widget _typeChip(CommissionProvider p, String label, String? type) {
    final selected = p.typeFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        avatar: Icon(Icons.label_outline,
            size: 15, color: selected ? kPurple : kTextGrey),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        onSelected: (_) => p.setTypeFilter(type),
        selectedColor: kPalePurple,
        backgroundColor: Colors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
            color: selected ? kPurple : kTextGrey,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
        side: BorderSide(color: selected ? kPurple : kBorder),
      ),
    );
  }
}
