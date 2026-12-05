
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'core/app_theme.dart';
import 'data/database_helper.dart';
import 'providers/commission_provider.dart';
import 'screens/home_shell.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo SQLite phù hợp với nền tảng
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await DatabaseHelper.instance.database;

  // Notification chỉ khởi tạo trên Android/iOS
  if (!kIsWeb) {
    await NotificationService.instance.init();
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => CommissionProvider()..load(),
      child: const ComApp(),
    ),
  );

  if (!kIsWeb) {
    unawaited(NotificationService.instance.requestPermission());
  }
}

class ComApp extends StatelessWidget {
  const ComApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'COM',
        theme: AppTheme.light,
        home: const HomeShell(),
      );
}
