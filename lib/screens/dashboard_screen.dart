import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../providers/commission_provider.dart';
import '../widgets/commission_card.dart';
import '../widgets/common.dart';
import 'commission_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final void Function(int tab) onGoTab;
  final VoidCallback onCreate;
  const DashboardScreen(
      {super.key, required this.onGoTab, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CommissionProvider>();
    if (p.loading) return const Center(child: CircularProgressIndicator());
    final upcoming = p.byDeadline.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        ScreenTitle('Tổng quan',
            subtitle: 'Hôm nay, ${formatDate(DateTime.now())}'),
        const SizedBox(height: 14),
        // Thẻ tổng quan màu lavender
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: kPalePurple, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Thu nhập tháng này',
                  style: TextStyle(color: kTextGrey, fontSize: 12)),
              const SizedBox(height: 4),
              Text(formatMoney(p.monthReceived),
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: kPurple)),
              const SizedBox(height: 8),
              Text(
                  '${p.activeCount} đơn đang mở  ·  còn phải thu ${formatMoney(p.totalDue)}',
                  style: const TextStyle(color: kTextGrey, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _Stat('Tổng số', p.total, Icons.layers_outlined)),
          const SizedBox(width: 10),
          Expanded(
              child: _Stat(
                  'Đang thực hiện', p.inProgressCount, Icons.brush_outlined)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _Stat('Đã hoàn thành', p.completedCount,
                  Icons.check_circle_outline)),
          const SizedBox(width: 10),
          Expanded(
              child: _Stat(
                  'Chờ xử lý', p.pendingCount, Icons.hourglass_empty)),
        ]),
        SectionTitle('Deadline sắp đến',
            trailing: upcoming.isEmpty ? null : 'Xem tất cả',
            onTap: () => onGoTab(2)),
        if (upcoming.isEmpty)
          const SoftCard(child: EmptyState('Chưa có đơn nào đang xử lý'))
        else
          ...upcoming.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SoftCard(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              CommissionDetailScreen(commissionId: c.id!))),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(formatDateShort(c.deadline),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: c.isOverdue ? kDanger : kPurple)),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                c.isOverdue
                                    ? 'Quá hạn ${-c.daysLeft} ngày'
                                    : 'Còn ${c.daysLeft} ngày  ·  ${c.status.label}',
                                style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        c.isOverdue ? kDanger : kTextGrey)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: kTextGrey),
                    ],
                  ),
                ),
              )),
        SectionTitle('Đơn gần đây',
            trailing: p.recent.isEmpty ? null : 'Xem tất cả',
            onTap: () => onGoTab(1)),
        if (p.recent.isEmpty)
          const SoftCard(
              child: EmptyState('Chưa có commission nào.\nTạo đơn đầu tiên nhé!'))
        else
          ...p.recent.map(CommissionCard.new),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add),
          label: const Text('Tạo commission mới'),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _Stat(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) => SoftCard(
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: kPalePurple, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: kPurple, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$value',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 11, color: kTextGrey)),
                ],
              ),
            ),
          ],
        ),
      );
}
