import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'src/providers/settings_provider.dart';
import 'src/providers/template_provider.dart';
import 'src/providers/trip_provider.dart';
import 'src/screens/main_shell_screen.dart';
import 'src/services/db_service.dart';
import 'src/services/pro_controller.dart';
import 'src/services/settings_service.dart';
import 'src/services/template_service.dart';
import 'src/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 日本語ロケール（日付表示用）の初期化
  await initializeDateFormatting('ja_JP', null);

  // ローカルデータベース（Hive）の初期化
  final dbService = DbService();
  await dbService.init();

  final templateService = TemplateService();
  await templateService.init();

  final settingsService = SettingsService();
  await settingsService.init();

  final proController = ProController(settingsService);
  await proController.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TripProvider(dbService)..loadTrips(),
        ),
        ChangeNotifierProvider(
          create: (_) => TemplateProvider(templateService)..loadTemplates(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(settingsService)..loadSettings(),
        ),
        ChangeNotifierProvider.value(
          value: proController,
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PackWise - スマートな持ち物リスト',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShellScreen(),
    );
  }
}
