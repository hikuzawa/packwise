import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'src/l10n/app_l10n.dart';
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

  // 日付表示用ロケール（日本語・英語）の初期化
  await initializeDateFormatting('ja_JP', null);
  await initializeDateFormatting('en_US', null);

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
    final appLocale = context.watch<SettingsProvider>().appLanguage.locale;

    return MaterialApp(
      onGenerateTitle: (context) => AppL10n.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: appLocale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale != null && deviceLocale.languageCode == 'ja') {
          return const Locale('ja');
        }
        return const Locale('en');
      },
      home: const MainShellScreen(),
    );
  }
}
