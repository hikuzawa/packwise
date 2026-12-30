import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:packwise/src/data/presets.dart';
import 'package:packwise/src/l10n/app_l10n.dart';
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
  final japaneseRegex = RegExp(r'[\u3040-\u30FF\u4E00-\u9FFF]');

  group('Redesign Logic Tests', () {
    test('starter templates match expected counts and weights in JA and EN', () {
      final templatesJa = buildStarterTemplates();
      expect(templatesJa.length, 3);
      expect(templatesJa[0].name, '国内1泊出張');
      expect(templatesJa[0].totalItemCount, 14);
      expect(templatesJa[0].totalWeightGrams, 3800);

      expect(templatesJa[1].name, '海外LCC 7kg');
      expect(templatesJa[1].totalItemCount, 22);
      expect(templatesJa[1].totalWeightGrams, 6150);
      expect(
        templatesJa[1].totalWeightGrams <= templatesJa[1].weightLimitGrams,
        isTrue,
      );

      expect(templatesJa[2].name, '防災リュック');
      expect(templatesJa[2].totalItemCount, 19);
      expect(templatesJa[2].totalWeightGrams, 5110);

      final templatesEn = buildStarterTemplates(isEnglish: true);
      expect(templatesEn.length, 3);
      for (var i = 0; i < templatesJa.length; i++) {
        expect(templatesEn[i].id, templatesJa[i].id);
        expect(templatesEn[i].totalItemCount, templatesJa[i].totalItemCount);
        expect(
          templatesEn[i].totalWeightGrams,
          templatesJa[i].totalWeightGrams,
        );
        expect(japaneseRegex.hasMatch(templatesEn[i].name), isFalse);
        expect(japaneseRegex.hasMatch(templatesEn[i].tag), isFalse);
        for (final item in templatesEn[i].items) {
          expect(japaneseRegex.hasMatch(item.name), isFalse);
        }
      }
    });

    test(
        'TripProvider supports count stepper, weight limit edit, and new presets',
        () async {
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

    test('TripProvider generates English default items with zero Japanese',
        () async {
      final provider = TripProvider(_InMemoryDbService());
      for (final purpose in const ['観光', '出張', 'アウトドア', '帰省']) {
        for (final climate in const ['暖かい', '涼しい', '寒い', '雨']) {
          final trip = await provider.addTripAndReturn(
            name: 'Global Trip',
            departureDate: DateTime(2026, 9, 10),
            durationDays: 3,
            purpose: purpose,
            climate: climate,
            weightLimitGrams: 7000,
            isEnglish: true,
          );
          expect(trip.items, isNotEmpty);
          for (final item in trip.items) {
            expect(
              japaneseRegex.hasMatch(item.name),
              isFalse,
              reason:
                  'Unexpected Japanese in item "${item.name}" for $purpose/$climate',
            );
          }
        }
      }
    });

    test('TripProvider creates trip from template with unpacked cloned items',
        () async {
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

    test('AppSettings formats metric, imperial, and localized limits accurately',
        () {
      const metric = AppSettings(weightUnit: WeightUnit.metric);
      expect(metric.formatWeight(5400, decimals: 1), '5.4kg');
      expect(metric.formatItemWeight(1300), '1,300g');
      expect(metric.formatLimit(7000), '7.0kg');
      expect(metric.formatLimit(0), '制限なし');
      expect(metric.formatLimit(0, l10n: AppL10n.en), 'No Limit');
      expect(
        metric.formatLimitTagLabel(7000, AppL10n.en),
        '7 kg / 15.4 lb (LCC Carry-on)',
      );
      expect(AppLanguage.system.locale, isNull);
      expect(AppLanguage.ja.locale, const Locale('ja'));
      expect(AppLanguage.en.locale, const Locale('en'));

      const imperial = AppSettings(weightUnit: WeightUnit.imperial);
      expect(imperial.formatWeight(4536, decimals: 1), '10.0 lb');
      expect(imperial.formatItemWeight(284), '10.0oz');
    });

    test('AffiliateService builds JA and EN URLs without Japanese leaks in EN',
        () {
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

      final enHomeCards = AffiliateService.buildHomePartnerCards(
        trip,
        isEnglish: true,
      );
      expect(enHomeCards.length, 2);
      for (final card in enHomeCards) {
        expect(card.isJalan, isFalse);
        expect(card.url.host, 'www.amazon.com');
        expect(japaneseRegex.hasMatch(card.title), isFalse);
        expect(japaneseRegex.hasMatch(card.subtitle), isFalse);
        expect(japaneseRegex.hasMatch(card.ctaLabel), isFalse);
      }

      final overRecs = AffiliateService.buildDetailGearRecommendations(
        trip,
        isOverWeight: true,
      );
      expect(overRecs.first.title, 'デジタル吊り下げ秤');
      expect(overRecs.first.url.host, 'www.amazon.co.jp');

      final enOverRecs = AffiliateService.buildDetailGearRecommendations(
        trip,
        isOverWeight: true,
        isEnglish: true,
      );
      expect(enOverRecs.first.url.host, 'www.amazon.com');
      for (final rec in enOverRecs) {
        expect(japaneseRegex.hasMatch(rec.title), isFalse);
        expect(japaneseRegex.hasMatch(rec.meta), isFalse);
      }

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

    test(
        'ProController persists entitlement and localizes price and status messages',
        () async {
      final settingsService = _InMemorySettingsService();
      final pro = ProController(settingsService, enableStoreListener: false);
      addTearDown(pro.dispose);

      await pro.init();
      expect(ProController.defaultProductId, 'com.hikuzawa.packwise.pro');
      expect(ProController.productId, 'com.hikuzawa.packwise.pro');
      expect(pro.isPro, isFalse);
      expect(pro.priceLabel, '¥500');
      expect(pro.localizedPriceLabel(AppL10n.en), '\$2.99');

      await pro.buyPro();
      expect(pro.statusMessage, isNotNull);
      expect(pro.localizedStatusMessage(AppL10n.en), isNotNull);
      expect(
        japaneseRegex.hasMatch(pro.localizedStatusMessage(AppL10n.en)!),
        isFalse,
      );
      expect(pro.isPro, isFalse);

      await pro.restorePurchases();
      expect(pro.statusMessage, isNotNull);
      expect(
        japaneseRegex.hasMatch(pro.localizedStatusMessage(AppL10n.en)!),
        isFalse,
      );

      await pro.setProForTesting(true);
      expect(pro.isPro, isTrue);
      expect(settingsService.loadSettings().isPro, isTrue);
    });
  });
}
