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
  // Intentionally seeded in Japanese (like an existing device) to prove
  // English mode dynamically localizes built-in templates with zero leaks.
  List<PackingTemplate> _list = buildStarterTemplates(isEnglish: false);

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
    _list = buildStarterTemplates(isEnglish: false);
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

final _japaneseRegex = RegExp(r'[\u3040-\u30FF\u4E00-\u9FFF]');

void _expectNoJapaneseTextInTree(WidgetTester tester, String screenName) {
  final texts = tester.widgetList<Text>(find.byType(Text));
  final leaks = <String>[];
  for (final t in texts) {
    final value = t.data ?? t.textSpan?.toPlainText() ?? '';
    if (_japaneseRegex.hasMatch(value)) {
      leaks.add(value);
    }
  }
  expect(
    leaks,
    isEmpty,
    reason: 'Found Japanese text leaking in English mode on $screenName: $leaks',
  );
}

Trip _sampleEnglishOverweightTrip() {
  return Trip(
    id: 'trip_tokyo_en',
    name: 'Tokyo 4-Day Trip',
    departureDate: DateTime.now().add(const Duration(days: 5)),
    durationDays: 4,
    purpose: '観光',
    climate: '寒い',
    weightLimitGrams: 7000,
    items: [
      PackingItem(
        id: 'p1',
        name: 'Winter Coat',
        category: '衣類',
        weightGrams: 1200,
        count: 1,
        isPacked: true,
      ),
      PackingItem(
        id: 'p2',
        name: 'Laptop',
        category: 'ガジェット',
        weightGrams: 6200,
        count: 1,
        isPacked: false,
      ),
    ],
  );
}

Widget _wrapApp({
  required Widget child,
  required Locale locale,
  List<Trip> initialTrips = const [],
}) {
  final db = _FakeDb(initialTrips);
  final tpl = _FakeTemplates();
  final settings = _FakeSettings();
  final pro = ProController(settings, enableStoreListener: false);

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

  testWidgets('English locale renders all 3 MainShell tabs with zero Japanese',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrapApp(
        child: const MainShellScreen(),
        locale: const Locale('en'),
        initialTrips: [_sampleEnglishOverweightTrip()],
      ),
    );
    await tester.pumpAndSettle();

    // Trips tab
    expect(find.text('Next Trip'), findsOneWidget);
    expect(find.text('Works Offline'), findsOneWidget);
    expect(find.text('7 kg / 15.4 lb (LCC Carry-on)'), findsOneWidget);
    expect(find.text('Sightseeing'), findsOneWidget);
    expect(find.text('Cold'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'MainShell/Trips');

    // Templates tab
    await tester.tap(find.text('Templates'));
    await tester.pumpAndSettle();
    expect(find.text('1-Night Business Trip'), findsOneWidget);
    expect(find.text('LCC 7kg Carry-On'), findsOneWidget);
    expect(find.text('Emergency Go-Bag'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'MainShell/Templates');

    // Settings tab
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Upgrade to Pro'), findsOneWidget);
    expect(find.text('Display & Packing'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Export CSV Backup'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Export CSV Backup'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'MainShell/Settings');
  });

  testWidgets('English locale renders TripDetailScreen with zero Japanese',
      (tester) async {
    usePhoneViewport(tester);
    final trip = _sampleEnglishOverweightTrip();
    await tester.pumpWidget(
      _wrapApp(
        child: TripDetailScreen(tripId: trip.id),
        locale: const Locale('en'),
        initialTrips: [trip],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Overweight Fixes & Travel Gear'), findsOneWidget);
    expect(find.text('Bag Weight'), findsOneWidget);
    expect(find.text('Clothing'), findsWidgets);
    expect(find.text('Gadgets'), findsWidgets);
    expect(find.text('Add Item'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'TripDetailScreen');
  });

  testWidgets(
      'English locale CreateTripScreen generates English items with zero Japanese',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrapApp(
        child: const CreateTripScreen(),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Trip'), findsOneWidget);
    expect(find.text('LCC Carry-on'), findsOneWidget);
    expect(find.text('7 kg / 15.4 lb'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'CreateTripScreen');

    await tester.enterText(find.byType(TextFormField).first, 'Seattle Weekend');
    await tester.tap(find.text('Generate Packing List'));
    await tester.pumpAndSettle();

    expect(find.text('Seattle Weekend'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'TripDetailScreen (after CreateTrip)');
  });

  testWidgets('English locale AddItemSheet renders with zero Japanese',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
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

    expect(find.text('T-Shirt 180g'), findsOneWidget);
    await tester.tap(find.text('T-Shirt 180g'));
    await tester.pumpAndSettle();

    expect(find.text('Add Item (+180g)'), findsOneWidget);
    expect(find.text('● Within limit'), findsOneWidget);
    _expectNoJapaneseTextInTree(tester, 'AddItemSheet');
  });
}
