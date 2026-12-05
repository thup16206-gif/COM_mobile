import 'package:flutter_test/flutter_test.dart';
import 'package:com_mobile/core/formatters.dart';

void main() {
  test('parseMoney đọc đúng số tiền người dùng nhập', () {
    expect(parseMoney('1.500.000'), 1500000);
    expect(parseMoney('abc'), 0);
  });
}