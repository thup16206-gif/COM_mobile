import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/commission.dart';
import '../providers/commission_provider.dart';
import '../services/notification_service.dart';
import '../widgets/commission_card.dart';
import '../widgets/common.dart';

/// Lịch tháng: chấm tím = có đơn đến hạn, chấm đỏ = có đơn quá hạn.
/// Bấm vào một ngày để xem các đơn đến hạn ngày đó.
class DeadlineScreen extends StatefulWidget {
  const DeadlineScreen({super.key});

  @override
  State<DeadlineScreen> createState() => _DeadlineScreenState();
}

class _DeadlineScreenState extends State<DeadlineScreen>
    with WidgetsBindingObserver {
  DateTime _focused = DateTime.now();
  DateTime? _selected;
  bool? _notifEnabled; // null = chưa kiểm tra xong

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkNotif();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Quay lại app (ví dụ sau khi bật trong Cài đặt) thì kiểm tra lại.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkNotif();
  }

  Future<void> _checkNotif() async {
    final ok = await NotificationService.instance.areEnabled();
    if (mounted) setState(() => _notifEnabled = ok);
  }

  Future<void> _enableNotif() async {
    final messenger = ScaffoldMessenger.of(context);
    final granted = await NotificationService.instance.requestPermission();
    await _checkNotif();
    if (!granted) {
      messenger.showSnackBar(const SnackBar(
          content: Text(
              'Chưa được cho phép. Vào Cài đặt > Ứng dụng > COM > Thông báo để bật.')));
    }
  }

  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  Future<void> _runTest(Future<void> Function() action, String okMessage) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await NotificationService.instance.requestPermission();
      await _checkNotif();
      await action();
      messenger.showSnackBar(SnackBar(content: Text(okMessage)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Không gửi được: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CommissionProvider>();
    if (p.loading) return const Center(child: CircularProgressIndicator());

    final list = p.byDeadline; // chỉ các đơn còn đang xử lý
    final overdue = list.where((c) => c.isOverdue).toList();
    final onTime = list.where((c) => !c.isOverdue).toList();
    List<Commission> eventsOf(DateTime day) =>
        list.where((c) => isSameDay(c.deadline, day)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        ScreenTitle('Nhắc deadline',
            subtitle:
                '${formatDate(DateTime.now())}  ·  ${overdue.length} quá hạn  ·  ${onTime.length} còn hạn'),
        if (_notifEnabled == false) ...[
          const SizedBox(height: 10),
          SoftCard(
            color: kPalePurple,
            child: Row(children: [
              const Icon(Icons.notifications_off_outlined, color: kPurple),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Bật thông báo để được nhắc khi đơn sắp đến hạn',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _enableNotif,
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10)),
                child: const Text('Bật'),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _runTest(
                  NotificationService.instance.showTestNow,
                  'Đã gửi thông báo thử'),
              icon: const Icon(Icons.notifications_active_outlined, size: 18),
              label: const Text('Thử ngay', style: TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _runTest(
                  NotificationService.instance.scheduleTestIn30s,
                  'Đã hẹn thông báo sau 30 giây'),
              icon: const Icon(Icons.schedule, size: 18),
              label: const Text('Hẹn sau 30 giây',
                  style: TextStyle(fontSize: 12)),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
          child: TableCalendar<Commission>(
            firstDay: DateTime(2020),
            lastDay: DateTime(2100),
            focusedDay: _focused,
            startingDayOfWeek: StartingDayOfWeek.monday,
            availableCalendarFormats: const {CalendarFormat.month: 'Tháng'},
            selectedDayPredicate: (d) =>
                _selected != null && isSameDay(_selected, d),
            eventLoader: eventsOf,
            onDaySelected: (selected, focused) => setState(() {
              _selected = isSameDay(_selected, selected) ? null : selected;
              _focused = focused;
            }),
            onPageChanged: (focused) => _focused = focused,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: const CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration:
                  BoxDecoration(color: kPaleLavender, shape: BoxShape.circle),
              todayTextStyle:
                  TextStyle(color: kPurple, fontWeight: FontWeight.w700),
              selectedDecoration:
                  BoxDecoration(color: kPurple, shape: BoxShape.circle),
            ),
            calendarBuilders: CalendarBuilders(
              headerTitleBuilder: (context, day) => Center(
                child: Text(monthLabel(day),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
              ),
              dowBuilder: (context, day) => Center(
                child: Text(_weekdays[day.weekday - 1],
                    style: const TextStyle(
                        fontSize: 11,
                        color: kTextGrey,
                        fontWeight: FontWeight.w600)),
              ),
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return null;
                final hasOverdue = events.any((c) => c.isOverdue);
                return Positioned(
                  bottom: 4,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: hasOverdue ? kDanger : kPurple,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (_selected != null) ...[
          SectionTitle('Đến hạn ngày ${formatDate(_selected!)}'),
          if (eventsOf(_selected!).isEmpty)
            const SoftCard(child: EmptyState('Không có đơn nào đến hạn ngày này'))
          else
            ...eventsOf(_selected!).map(CommissionCard.new),
        ],
        SectionTitle('Quá hạn (${overdue.length})'),
        if (overdue.isEmpty)
          const SoftCard(child: EmptyState('Không có đơn nào quá hạn'))
        else
          ...overdue.map(CommissionCard.new),
        SectionTitle('Còn hạn (${onTime.length})'),
        if (onTime.isEmpty)
          const SoftCard(child: EmptyState('Không có đơn nào sắp đến hạn'))
        else
          ...onTime.map(CommissionCard.new),
      ],
    );
  }
}
