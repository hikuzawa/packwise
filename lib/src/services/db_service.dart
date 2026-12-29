import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/packing_item.dart';
import '../models/trip.dart';

/// Hiveデータベースへの接続と初期化を担当するサービス。
class DbService {
  /// 旅行データを保存するボックス名
  static const String _boxName = 'trips';

  /// Hive の初期化、アダプター登録、ボックスのオープンを行う。
  Future<void> init() async {
    try {
      await Hive.initFlutter();

      // アダプターの登録（重複登録を避けるため、登録済みかどうかチェック）
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(PackingItemAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TripAdapter());
      }

      // ボックスのオープン
      await Hive.openBox<Trip>(_boxName);
    } catch (e) {
      debugPrint('Hive初期化エラー: $e');
      rethrow;
    }
  }

  /// すべての旅行データを取得する
  List<Trip> getAllTrips() {
    try {
      final box = Hive.box<Trip>(_boxName);
      return box.values.toList();
    } catch (e) {
      debugPrint('旅行データの取得エラー: $e');
      return [];
    }
  }

  /// 旅行データを保存または更新する
  Future<void> saveTrip(Trip trip) async {
    try {
      final box = Hive.box<Trip>(_boxName);
      await box.put(trip.id, trip);
    } catch (e) {
      debugPrint('旅行データの保存エラー: $e');
      rethrow;
    }
  }

  /// 旅行データを削除する
  Future<void> deleteTrip(String id) async {
    try {
      final box = Hive.box<Trip>(_boxName);
      await box.delete(id);
    } catch (e) {
      debugPrint('旅行データの削除エラー: $e');
      rethrow;
    }
  }

  /// すべてのデータを消去する（データリセット用）
  Future<void> clearAll() async {
    try {
      final box = Hive.box<Trip>(_boxName);
      await box.clear();
    } catch (e) {
      debugPrint('データベースのクリアエラー: $e');
      rethrow;
    }
  }
}
