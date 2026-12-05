import 'package:flutter/material.dart';

/// Bảng màu lavender lấy từ mockup.
const kPurple = Color(0xFF7960B5);
const kPalePurple = Color(0xFFF1ECFA);
const kBorder = Color(0xFFECE7F4);
const kBackground = Color(0xFFFAF9FC);
const kTextDark = Color(0xFF2B2538);
const kTextGrey = Color(0xFF8C879A);
const kDanger = Color(0xFFD64B63);
const kSuccess = Color(0xFF2F8F5B);

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: kPurple, primary: kPurple);
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: kBackground,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: kBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: kTextDark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: border(kBorder),
        enabledBorder: border(kBorder),
        focusedBorder: border(kPurple),
        errorBorder: border(kDanger),
        focusedErrorBorder: border(kDanger),
        hintStyle: const TextStyle(color: kTextGrey, fontSize: 13),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: kPaleLavender,
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
            TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? kPurple
                  : kTextGrey,
            )),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: kPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

const kPaleLavender = Color(0xFFE6DEF5);
