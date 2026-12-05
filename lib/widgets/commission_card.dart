import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/commission.dart';
import '../screens/commission_detail_screen.dart';
import 'common.dart';

class CommissionCard extends StatelessWidget {
  final Commission c;
  const CommissionCard(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final overdue = c.isOverdue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CommissionDetailScreen(commissionId: c.id!)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: kPalePurple, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.brush_outlined, color: kPurple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('${c.artworkType}  ·  ${c.customerName}  ·  ${c.code}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kTextGrey, fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      StatusChip(c.status),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          overdue
                              ? 'Quá hạn ${-c.daysLeft} ngày'
                              : 'Hạn ${formatDate(c.deadline)}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              color: overdue ? kDanger : kTextGrey,
                              fontWeight:
                                  overdue ? FontWeight.w700 : FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ProgressLine(c.progress),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(formatMoney(c.price),
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
