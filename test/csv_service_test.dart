import 'package:flutter_test/flutter_test.dart';
import 'package:packwise/src/models/packing_item.dart';
import 'package:packwise/src/models/trip.dart';
import 'package:packwise/src/services/csv_service.dart';

void main() {
  group('CsvService Tests', () {
    test('buildTripsCsv includes UTF-8 BOM and header for empty list', () {
      final csv = CsvService.buildTripsCsv(const []);
      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv, contains('旅行ID,旅行名,出発日,日数,目的,気候,制限重量(g),品名,カテゴリ,単体重量(g),個数,合計重量(g),パッキング済'));
    });

    test('buildTripsCsv escapes commas and double quotes per RFC 4180', () {
      final trip = Trip(
        id: 't1',
        name: '沖縄, 那覇 "3泊4日"',
        departureDate: DateTime(2026, 5, 3),
        durationDays: 4,
        purpose: '観光',
        climate: '暖かい',
        weightLimitGrams: 7000,
        items: [
          PackingItem(
            id: 'i1',
            name: 'Tシャツ, 白',
            category: '衣類',
            weightGrams: 180,
            count: 3,
            isPacked: true,
          ),
        ],
      );

      final csv = CsvService.buildTripsCsv([trip]);
      expect(csv, contains('"沖縄, 那覇 ""3泊4日"""'));
      expect(csv, contains('"Tシャツ, 白"'));
      expect(csv, contains(',180,3,540,1'));
    });

    test('buildTripsCsv emits row for trip with zero items', () {
      final trip = Trip(
        id: 't2',
        name: '日帰り旅',
        departureDate: DateTime(2026, 6, 1),
        durationDays: 1,
        purpose: '帰省',
        climate: '涼しい',
        weightLimitGrams: 0,
        items: const [],
      );

      final csv = CsvService.buildTripsCsv([trip]);
      expect(csv, contains('t2,日帰り旅,2026-06-01,1,帰省,涼しい,0,,,0,0,0,0'));
    });
  });
}
