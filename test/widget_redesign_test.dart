import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:packwise/src/data/presets.dart';
import 'package:packwise/src/l10n/app_l10n.dart';
import 'package:packwise/src/models/app_settings.dart';
import 'package:packwise/src/models/packing_item.dart';
import 'package:packwise/src/models/packing_template.dart';
import 'package:packwise/src/models/trip.dart';
import 'package:packwise/src/providers/settings_provider.dart';
import 'package:packwise/src/providers/template_provider.dart';
import 'package:packwise/src/providers/trip_provider.dart';
import 'package:packwise/src/screens/create_trip_screen.dart';
import 'package:packwise/src/screens/main_shell_screen.dart';
import 'package:packwise/src/screens/trip_detail_screen.dart';
import 'package:packwise/src/services/db_service.dart';
import 'package:packwise/src/services/pro_controller.dart';
import 'package:packwise/src/services/settings_service.dart';
import 'package:packwise/src/services/template_service.dart';
import 'package:packwise/src/theme/app_theme.dart';
import 'package:packwise/src/widgets/add_item_sheet.dart';
import 'package:provider/provider.dart';

class _FakeDb implements DbService {
  final Map<String, Trip> _map = {};

  _FakeDb([List<Trip> initial = const []]) {
    for (final t in initial) {
      _map[t.id] = t;
    }
  }

  @override
  Future<void> init() async {}

  @override
  List<Trip> getAllTrips() => _map.values.toList();

  @override
  Future<void> saveTrip(Trip trip) async => _map[trip.id] = trip;

  @override
  Future<void> deleteTrip(String id) async => _map.remove(id);

  @override
  Future<void> clearAll() async => _map.clear();
}

class _FakeTemplates implements TemplateService {
  List<PackingTemplate> _list = buildStarterTemplates();

  @override
  Future<void> init() async {}

  @override
  List<PackingTemplate> getAllTemplates() => List.of(_list);

  @override
  Future<void> saveTemplate(PackingTemplate template) async {
    _list.removeWhere((t) => t.id == template.id);
    _list.add(template);
  }

  @override
  Future<void> deleteTemplate(String id) async {
    _list.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> resetTemplates() async {
    _list = buildStarterTemplates();
  }
}

class _FakeSettings implements SettingsService {
  AppSettings _settings = const AppSettings();

  @override
  Future<void> init() async {}

  @override
  AppSettings loadSettings() => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> resetSettings() async {
    _settings = const AppSettings();
  }
}

Widget _wrapWithProviders({
  required Widget child,
  List<Trip> initialTrips = const [],
  ProController? proController,
  Locale locale = const Locale('ja'),
}) {
  final db = _FakeDb(initialTrips);
  final tpl = _FakeTemplates();
  final settings = _FakeSettings();
  final pro =
      proController ?? ProController(settings, enableStoreListener: false);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => TripProvider(db)..loadTrips()),
      ChangeNotifierProvider(
        create: (_) => TemplateProvider(tpl)..loadTemplates(),
      ),
      ChangeNotifierProvider(
        create: (_) => SettingsProvider(settings)..loadSettings(),
      ),
      ChangeNotifierProvider.value(value: pro),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      locale: locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

Trip _sampleOverweightTrip() {
  return Trip(
    id: 'trip_sapporo',
    name: '札幌・小樽 冬旅',
    departureDate: DateTime.now().add(const Duration(days: 5)),
    durationDays: 3,
    purpose: '観光',
    climate: '寒い',
    weightLimitGrams: 7000,
    items: [
      PackingItem(
        id: 'p1',
        name: '厚手のコート',
        category: '衣類',
        weightGrams: 1200,
        count: 1,
        isPacked: true,
      ),
      PackingItem(
        id: 'p2',
        name: 'ノートPC',
        category: 'ガジェット',
        weightGrams: 6200,
        count: 1,
        isPacked: false,
      ),
    ],
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ja_JP', null);
    await initializeDateFormatting('en_US', null);
  });

  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('MainShell switches 3 tabs, shows CSV only, and hides PR on Pro',
      (tester) async {
    usePhoneViewport(tester);
    final fakeSettings = _FakeSettings();
    final proController =
        ProController(fakeSettings, enableStoreListener: false);
    addTearDown(proController.dispose);

    await tester.pumpWidget(
      _wrapWithProviders(
        child: const MainShellScreen(),
        initialTrips: [_sampleOverweightTrip()],
        proController: proController,
      ),
    );
    await tester.pumpAndSettle();

    // ホーム画面
    expect(find.text('次の出発'), findsOneWidget);
    expect(find.text('札幌・小樽 冬旅'), findsOneWidget);
    expect(find.text('PR'), findsWidgets);

    // テンプレートタブへ切替
    await tester.tap(find.text('テンプレート'));
    await tester.pumpAndSettle();
    expect(find.text('国内1泊出張'), findsOneWidget);
    expect(find.text('海外LCC 7kg'), findsOneWidget);
    expect(find.text('防災リュック'), findsOneWidget);

    // 設定タブへ切替
    await tester.tap(find.text('設定').last);
    await tester.pumpAndSettle();
    expect(find.text('CSV書き出し・バックアップ'), findsOneWidget);
    expect(find.text('CSVバックアップ書き出し'), findsOneWidget);
    expect(find.textContaining('JSON'), findsNothing);
    expect(find.textContaining('プレビュー'), findsNothing);
    expect(find.text('予約・ギアPR表示'), findsOneWidget);
    expect(find.text('ON（Proで非表示）'), findsOneWidget);

    // StoreKit 経由で Pro が解放された状態を検証
    await proController.setProForTesting(true);
    await tester.pumpAndSettle();
    expect(find.text('OFF（Pro有効）'), findsOneWidget);

    // 旅行タブに戻ると PR セクションが非表示になっている
    await tester.tap(find.text('旅行'));
    await tester.pumpAndSettle();
    expect(find.text('PR'), findsNothing);
  });

  testWidgets('TripDetailScreen filters unpacked items and updates count',
      (tester) async {
    usePhoneViewport(tester);
    final trip = _sampleOverweightTrip();
    await tester.pumpWidget(
      _wrapWithProviders(
        child: TripDetailScreen(tripId: trip.id),
        initialTrips: [trip],
      ),
    );
    await tester.pumpAndSettle();

    // 超過警告 & Amazon PR ギア提案カードが表示される
    expect(find.text('超過対策・買い足しギア'), findsOneWidget);
    expect(find.text('厚手のコート'), findsOneWidget);
    expect(find.text('ノートPC'), findsOneWidget);

    // 未完了のみフィルタで厚手のコート（packed=true）が隠れる
    await tester.tap(find.text('未完了のみ'));
    await tester.pumpAndSettle();
    expect(find.text('厚手のコート'), findsNothing);
    expect(find.text('ノートPC'), findsOneWidget);

    // 個数 + ボタンをタップ
    await tester.tap(find.bySemanticsLabel('ノートPCを増やす'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('CreateTripScreen submits trip with preset options',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrapWithProviders(child: const CreateTripScreen()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '沖縄・那覇 3泊4日');
    await tester.tap(find.text('持ち物リストを自動生成'));
    await tester.pumpAndSettle();

    expect(find.text('沖縄・那覇 3泊4日'), findsOneWidget);
    expect(find.text('制限変更'), findsOneWidget);
  });

  testWidgets('AddItemSheet fills fields from one-tap weight preset',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('ja'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          AppL10n.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const Scaffold(
          body: AddItemSheet(
            currentTotalGrams: 5400,
            weightLimitGrams: 7000,
            settings: AppSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tシャツ 180g'));
    await tester.pumpAndSettle();

    expect(find.text('アイテムを追加 (+180g)'), findsOneWidget);
    expect(find.text('● 余裕あり'), findsOneWidget);
  });
}
