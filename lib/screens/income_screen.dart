import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../core/formatters.dart';
import '../providers/commission_provider.dart';
import '../widgets/common.dart';

/// Giai đoạn 1-2: số liệu thật từ bảng payments + lịch sử giao dịch.
/// Biểu đồ doanh thu theo tháng sẽ làm ở giai đoạn 4.
class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CommissionProvider>();
    if (p.loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        ScreenTitle('Thu nhập', subtitle: monthLabel(DateTime.now())),
        const SizedBox(height: 14),
        SoftCard(
          color: kPalePurple,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tổng tiền đã nhận',
                  style: TextStyle(color: kTextGrey, fontSize: 12)),
              const SizedBox(height: 4),
              Text(formatMoney(p.totalReceived),
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: kPurple)),
              const SizedBox(height: 8),
              Text('Trong tháng này: ${formatMoney(p.monthReceived)}',
                  style: const TextStyle(fontSize: 12, color: kTextGrey)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _Box('Tổng doanh thu', formatMoney(p.totalRevenue))),
          const SizedBox(width: 10),
          Expanded(
              child: _Box('Còn phải thu', formatMoney(p.totalDue),
                  color: kDanger)),
        ]),
        const SectionTitle('Lịch sử thanh toán'),
        if (p.payments.isEmpty)
          const SoftCard(child: EmptyState('Chưa có giao dịch nào'))
        else
          ...p.payments.map((x) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SoftCard(
                  child: Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(x.customerName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          Text(
                              '${x.commissionTitle}  ·  ${kPaymentTypes[x.type] ?? x.type}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: kTextGrey, fontSize: 12)),
                          Text(formatDateTime(x.paidAt),
                              style: const TextStyle(
                                  color: kTextGrey, fontSize: 11)),
                        ],
                      ),
                    ),
                    Text('+${formatMoney(x.amount)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: kSuccess)),
                  ]),
                ),
              )),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _Box(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) => SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: kTextGrey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: color ?? kTextDark)),
          ],
        ),
      );
}
