
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../core/formatters.dart';
import '../models/commission.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deadline_reminders',
      'Nhắc deadline',
      channelDescription: 'Nhắc các commission sắp đến hạn',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (kIsWeb) return;

    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Không khởi tạo được thông báo: $e');
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb || !_ready) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return (await android?.requestNotificationsPermission()) ?? false;
  }

  Future<bool> areEnabled() async {
    if (kIsWeb || !_ready) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return (await android?.areNotificationsEnabled()) ?? false;
  }

  tz.TZDateTime _nineAm(int year, int month, int day) =>
      tz.TZDateTime(tz.local, year, month, day, 9);

  Future<void> syncAll(List<Commission> commissions) async {
    if (kIsWeb || !_ready) return;

    try {
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);

      for (final c in commissions) {
        if (c.id == null || !c.status.isActive) continue;

        final d = c.deadline;
        final dayBefore = _nineAm(d.year, d.month, d.day - 1);
        final dayOf = _nineAm(d.year, d.month, d.day);
        final info = '${c.title} · ${c.customerName}';

        if (dayBefore.isAfter(now)) {
          await _schedule(
            c.id! * 10 + 1,
            dayBefore,
            'Ngày mai đến hạn: ${c.title}',
            '$info — hạn ${formatDate(d)}',
          );
        }

        if (dayOf.isAfter(now)) {
          await _schedule(
            c.id! * 10 + 2,
            dayOf,
            'Hôm nay là deadline!',
            info,
          );
        }
      }
    } catch (e) {
      debugPrint('Không đặt được lời nhắc: $e');
    }
  }

  Future<void> _schedule(
    int id,
    tz.TZDateTime when,
    String title,
    String body,
  ) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  void _ensureReady() {
    if (kIsWeb || !_ready) {
      throw StateError('Thông báo không khả dụng trên Web hoặc chưa khởi tạo');
    }
  }

  Future<void> showTestNow() async {
    _ensureReady();

    await _plugin.show(
      id: 999999,
      title: 'COM – thông báo thử',
      body: 'Nếu bạn thấy dòng này thì thông báo đã hoạt động.',
      notificationDetails: _details,
    );
  }

  Future<void> scheduleTestIn30s() async {
    _ensureReady();

    await _plugin.zonedSchedule(
      id: 999998,
      title: 'COM – lời nhắc thử',
      body: 'Lời nhắc hẹn giờ đã chạy đúng.',
      scheduledDate:
          tz.TZDateTime.now(tz.local).add(const Duration(seconds: 30)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
