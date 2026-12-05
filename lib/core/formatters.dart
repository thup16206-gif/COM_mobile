import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);
final _date = DateFormat('dd/MM/yyyy');
final _dateShort = DateFormat('dd/MM');
final _dateTime = DateFormat('dd/MM/yyyy HH:mm');

String formatMoney(int v) => _money.format(v);
String formatDate(DateTime d) => _date.format(d);
String formatDateShort(DateTime d) => _dateShort.format(d);
String formatDateTime(DateTime d) => _dateTime.format(d);

/// Ngày lưu trong DB dạng yyyy-MM-dd.
String dbDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Tháng 10/2026"
String monthLabel(DateTime d) => 'Tháng ${d.month}/${d.year}';

/// Đổi chuỗi người dùng nhập ("1.500.000", "1500000") thành số nguyên.
int parseMoney(String s) =>
    int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
