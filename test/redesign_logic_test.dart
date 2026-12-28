import 'package:flutter_test/flutter_test.dart';
import 'package:packwise/src/data/presets.dart';
import 'package:packwise/src/models/app_settings.dart';
import 'package:packwise/src/models/packing_item.dart';
import 'package:packwise/src/models/trip.dart';
import 'package:packwise/src/providers/trip_provider.dart';
import 'package:packwise/src/services/affiliate_service.dart';
import 'package:packwise/src/services/db_service.dart';
import 'package:packwise/src/services/pro_controller.dart';
import 'package:packwise/src/services/settings_service.dart';

class _InMemoryDbService implements DbService {
  final Map<String, Trip> _store = {};

  @override
  Future<void> init() async {}

  @override
  List<Trip> getAllTrips() => _store.values.toList();

  @override
  Future<void> saveTrip(Trip trip) async {
    _store[trip.id] = trip;
  }

  @override
  Future<void> deleteTrip(String id) async {
    _store.remove(id);
  }

  @override
  Future<void> clearAll() async {
    _store.clear();
  }
}

class _InMemorySettingsService implements SettingsService {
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

void main() {
  group('Redesign Logic Tests', () {
    test('starter templates match expected counts and weights', () {
      final templates = buildStarterTemplates();
      expect(templates.length, 3);
      expect(templates[0].name, '国内1泊出張');
      expect(templates[0].totalItemCount, 14);
      expect(templates[0].totalWeightGrams, 3800);

      expect(templates[1].name, '海外LCC 7kg');
      expect(templates[1].totalItemCount, 22);
      expect(templates[1].totalWeightGrams, 6150);
      expect(templates[1].totalWeightGrams <= templates[1].weightLimitGrams, isTrue);

      expect(templates[2].name, '防災リュック');
      expect(templates[2].totalItemCount, 19);
      expect(templates[2].totalWeightGrams, 5110);
    });

    test('TripProvider supports count stepper, weight limit edit, and new presets', () async {
      final provider = TripProvider(_InMemoryDbService());
      final trip = await provider.addTripAndReturn(
        name: '実家帰省',
        departureDate: DateTime(2026, 8, 13),
        durationDays: 3,
        purpose: '帰省',
        climate: '涼しい',
        weightLimitGrams: 7000,
      );

      expect(trip.items.any((i) => i.name.contains('手土産')), isTrue);
      expect(trip.items.any((i) => i.name.contains('カーディガン')), isTrue);

      final item = trip.items.first;
      await provider.updateItemCount(trip.id, item.id, 2);
      expect(provider.trips.first.items.first.count, item.count + 2);

      // 下限 1 を割り込まないこと
      await provider.updateItemCount(trip.id, item.id, -10);
      expect(provider.trips.first.items.first.count, 1);

      await provider.updateWeightLimit(trip.id, 10000);
      expect(provider.trips.first.weightLimitGrams, 10000);
    });

    test('TripProvider creates trip from template with unpacked cloned items', () async {
      final provider = TripProvider(_InMemoryDbService());
      final tpl = buildStarterTemplates().first;
      final created = await provider.createTripFromTemplate(
        tpl,
        name: '大阪1泊出張',
        departureDate: DateTime(2026, 9, 1),
      );

      expect(created.name, '大阪1泊出張');
      expect(created.items.length, tpl.items.length);
      expect(created.items.every((i) => !i.isPacked), isTrue);
    });

    test('AppSettings formats metric and imperial weights accurately', () {
      const metric = AppSettings(weightUnit: WeightUnit.metric);
      expect(metric.formatWeight(5400, decimals: 1), '5.4kg');
      expect(metric.formatItemWeight(1300), '1,300g');
      expect(metric.formatLimit(7000), '7.0kg');
      expect(metric.formatLimit(0), '制限なし');

      const imperial = AppSettings(weightUnit: WeightUnit.imperial);
      expect(imperial.formatWeight(4536, decimals: 1), '10.0 lb');
      expect(imperial.formatItemWeight(284), '10.0oz');
    });

    test('AffiliateService builds keyword search URLs and supports ASP tags', () {
      final trip = Trip(
        id: 't1',
        name: '札幌・小樽 冬旅',
        departureDate: DateTime(2026, 12, 10),
        durationDays: 3,
        purpose: '観光',
        climate: '寒い',
        weightLimitGrams: 7000,
        items: [
          PackingItem(
            id: 'i1',
            name: 'コート',
            category: '衣類',
            weightGrams: 1000,
            count: 1,
          ),
        ],
      );

      final homeCards = AffiliateService.buildHomePartnerCards(trip);
      expect(homeCards.length, 2);
      expect(homeCards[0].url.host, contains('jalan.net'));
      expect(homeCards[1].url.host, contains('amazon.co.jp'));

      final overRecs = AffiliateService.buildDetailGearRecommendations(
        trip,
        isOverWeight: true,
      );
      expect(overRecs.first.title, 'デジタル吊り下げ秤');
      expect(overRecs.first.url.host, 'www.amazon.co.jp');

      final taggedAmazon = AffiliateService.buildAmazonSearchUri(
        '圧縮袋',
        tagOverride: 'mytag-22',
      );
      expect(taggedAmazon.host, 'www.amazon.co.jp');
      expect(taggedAmazon.queryParameters['tag'], 'mytag-22');

      final vcJalan = AffiliateService.buildJalanSearchUri(
        '沖縄・那覇',
        vcSidOverride: '12345',
        vcPidOverride: '67890',
      );
      expect(vcJalan.host, 'ck.jp.ap.valuecommerce.com');
      expect(vcJalan.path, '/servlet/referral');
      expect(vcJalan.queryParameters['sid'], '12345');
      expect(vcJalan.queryParameters['pid'], '67890');
      expect(vcJalan.queryParameters['vc_url'], contains('www.jalan.net'));
    });

    test('ProController persists entitlement and handles unavailable store safely', () async {
      final settingsService = _InMemorySettingsService();
      final pro = ProController(settingsService, enableStoreListener: false);
      addTearDown(pro.dispose);

      await pro.init();
      expect(pro.isPro, isFalse);
      expect(pro.priceLabel, '¥480');

      await pro.buyPro();
      expect(pro.statusMessage, isNotNull);
      expect(pro.isPro, isFalse);

      await pro.restorePurchases();
      expect(pro.statusMessage, isNotNull);

      await pro.setProForTesting(true);
      expect(pro.isPro, isTrue);
      expect(settingsService.loadSettings().isPro, isTrue);
    });
  });
}
