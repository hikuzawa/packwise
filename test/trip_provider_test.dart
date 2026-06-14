import 'package:flutter_test/flutter_test.dart';
import 'package:packwise/src/models/packing_item.dart';
import 'package:packwise/src/models/trip.dart';
import 'package:packwise/src/providers/trip_provider.dart';
import 'package:packwise/src/services/db_service.dart';

// DbServiceのフェイク（インメモリ）実装
class FakeDbService implements DbService {
  final Map<String, Trip> _storage = {};

  @override
  Future<void> init() async {}

  @override
  List<Trip> getAllTrips() => _storage.values.toList();

  @override
  Future<void> saveTrip(Trip trip) async {
    _storage[trip.id] = trip;
  }

  @override
  Future<void> deleteTrip(String id) async {
    _storage.remove(id);
  }

  @override
  Future<void> clearAll() async {
    _storage.clear();
  }
}

void main() {
  late FakeDbService fakeDbService;
  late TripProvider tripProvider;

  setUp(() {
    fakeDbService = FakeDbService();
    tripProvider = TripProvider(fakeDbService);
  });

  group('TripProvider Tests', () {
    test('addTrip should generate default items and save to DB', () async {
      // 旅行を追加
      await tripProvider.addTrip(
        name: '北海道旅行',
        departureDate: DateTime(2026, 7, 1),
        durationDays: 3,
        purpose: '観光',
        climate: '寒い',
        weightLimitGrams: 7000,
      );

      expect(tripProvider.trips.length, 1);
      final trip = tripProvider.trips.first;
      expect(trip.name, '北海道旅行');
      expect(trip.durationDays, 3);
      expect(trip.purpose, '観光');
      expect(trip.climate, '寒い');
      expect(trip.weightLimitGrams, 7000);

      // デフォルトアイテムが自動生成されていることを確認
      // 共通基本アイテム + 衣類(日数依存) + 観光アイテム + 寒い気候アイテム
      expect(trip.items.isNotEmpty, true);

      // 特定のアイテムが含まれているか検証
      final hasWallet = trip.items.any((item) => item.name.contains('財布'));
      final underwear = trip.items.firstWhere((item) => item.name.contains('下着'));
      final hasGloves = trip.items.any((item) => item.name.contains('手袋'));

      expect(hasWallet, true);
      expect(underwear.count, 3); // 3日間のため3個
      expect(hasGloves, true); // 「寒い」のため手袋が含まれる
    });

    test('deleteTrip should remove trip from list and DB', () async {
      await tripProvider.addTrip(
        name: '出張',
        departureDate: DateTime(2026, 7, 5),
        durationDays: 2,
        purpose: 'ビジネス',
        climate: '暖かい',
        weightLimitGrams: 0,
      );

      final tripId = tripProvider.trips.first.id;
      expect(tripProvider.trips.length, 1);

      await tripProvider.deleteTrip(tripId);
      expect(tripProvider.trips.isEmpty, true);
      expect(fakeDbService.getAllTrips().isEmpty, true);
    });

    test('addItem, updateItem, and deleteItem should manipulate items correctly', () async {
      await tripProvider.addTrip(
        name: 'キャンプ',
        departureDate: DateTime(2026, 8, 10),
        durationDays: 2,
        purpose: 'アウトドア',
        climate: '雨',
        weightLimitGrams: 0,
      );

      final tripId = tripProvider.trips.first.id;

      // 1. アイテムの追加
      final newItem = PackingItem(
        id: 'manual_1',
        name: '寝袋',
        category: 'その他',
        weightGrams: 1200,
        count: 1,
      );
      await tripProvider.addItem(tripId, newItem);

      var updatedTrip = tripProvider.trips.first;
      expect(updatedTrip.items.any((i) => i.id == 'manual_1'), true);

      // 2. アイテムの編集
      final editedItem = newItem.copyWith(name: '冬用寝袋', weightGrams: 1500);
      await tripProvider.updateItem(tripId, editedItem);

      updatedTrip = tripProvider.trips.first;
      final foundItem = updatedTrip.items.firstWhere((i) => i.id == 'manual_1');
      expect(foundItem.name, '冬用寝袋');
      expect(foundItem.weightGrams, 1500);

      // 3. パッキング状態の切り替え
      expect(foundItem.isPacked, false);
      await tripProvider.toggleItemPacked(tripId, 'manual_1');

      updatedTrip = tripProvider.trips.first;
      final toggledItem = updatedTrip.items.firstWhere((i) => i.id == 'manual_1');
      expect(toggledItem.isPacked, true);

      // 4. アイテムの削除
      await tripProvider.deleteItem(tripId, 'manual_1');
      updatedTrip = tripProvider.trips.first;
      expect(updatedTrip.items.any((i) => i.id == 'manual_1'), false);
    });
  });
}
