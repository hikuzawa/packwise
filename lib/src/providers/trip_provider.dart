import 'package:flutter/foundation.dart';
import '../models/packing_item.dart';
import '../models/trip.dart';
import '../services/db_service.dart';

/// 旅行データとパッキングリストの状態管理を行うProvider。
class TripProvider extends ChangeNotifier {
  final DbService _dbService;

  List<Trip> _trips = [];

  TripProvider(this._dbService);

  /// 管理されている旅行データのリスト
  List<Trip> get trips => _trips;

  /// データベースから旅行データをロードする
  void loadTrips() {
    _trips = _dbService.getAllTrips();
    // 出発日の昇順（日付が近い順）にソート
    _trips.sort((a, b) => a.departureDate.compareTo(b.departureDate));
    notifyListeners();
  }

  /// 旅行を追加する。自動的に初期の持ち物リストを生成して追加します。
  Future<void> addTrip({
    required String name,
    required DateTime departureDate,
    required int durationDays,
    required String purpose,
    required String climate,
    required int weightLimitGrams,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final items = _generateDefaultItems(durationDays, purpose, climate);

    final newTrip = Trip(
      id: id,
      name: name,
      departureDate: departureDate,
      durationDays: durationDays,
      purpose: purpose,
      climate: climate,
      weightLimitGrams: weightLimitGrams,
      items: items,
    );

    _trips.add(newTrip);
    // 出発日でソート
    _trips.sort((a, b) => a.departureDate.compareTo(b.departureDate));
    notifyListeners();

    await _dbService.saveTrip(newTrip);
  }

  /// 旅行を削除する
  Future<void> deleteTrip(String tripId) async {
    _trips.removeWhere((trip) => trip.id == tripId);
    notifyListeners();
    await _dbService.deleteTrip(tripId);
  }

  /// 旅行情報を更新する
  Future<void> updateTrip(Trip updatedTrip) async {
    final index = _trips.indexWhere((t) => t.id == updatedTrip.id);
    if (index != -1) {
      _trips[index] = updatedTrip;
      notifyListeners();
      await _dbService.saveTrip(updatedTrip);
    }
  }

  /// 指定した旅行に新しい持ち物を追加する
  Future<void> addItem(String tripId, PackingItem item) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final updatedItems = List<PackingItem>.from(trip.items)..add(item);
      final updatedTrip = trip.copyWith(items: updatedItems);
      _trips[index] = updatedTrip;
      notifyListeners();
      await _dbService.saveTrip(updatedTrip);
    }
  }

  /// 指定した旅行の持ち物を編集する
  Future<void> updateItem(String tripId, PackingItem updatedItem) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final itemIndex = trip.items.indexWhere((item) => item.id == updatedItem.id);
      if (itemIndex != -1) {
        final updatedItems = List<PackingItem>.from(trip.items);
        updatedItems[itemIndex] = updatedItem;
        final updatedTrip = trip.copyWith(items: updatedItems);
        _trips[index] = updatedTrip;
        notifyListeners();
        await _dbService.saveTrip(updatedTrip);
      }
    }
  }

  /// 指定した旅行の持ち物を削除する
  Future<void> deleteItem(String tripId, String itemId) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final updatedItems = List<PackingItem>.from(trip.items)
        ..removeWhere((item) => item.id == itemId);
      final updatedTrip = trip.copyWith(items: updatedItems);
      _trips[index] = updatedTrip;
      notifyListeners();
      await _dbService.saveTrip(updatedTrip);
    }
  }

  /// 指定した持ち物のパッキングチェック状態を切り替える
  Future<void> toggleItemPacked(String tripId, String itemId) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final itemIndex = trip.items.indexWhere((item) => item.id == itemId);
      if (itemIndex != -1) {
        final updatedItems = List<PackingItem>.from(trip.items);
        final item = updatedItems[itemIndex];
        updatedItems[itemIndex] = item.copyWith(isPacked: !item.isPacked);
        final updatedTrip = trip.copyWith(items: updatedItems);
        _trips[index] = updatedTrip;
        notifyListeners();
        await _dbService.saveTrip(updatedTrip);
      }
    }
  }

  /// 旅行日数、目的、気候に基づいて初期の持ち物リストを自動生成する
  List<PackingItem> _generateDefaultItems(
    int durationDays,
    String purpose,
    String climate,
  ) {
    final List<PackingItem> defaultItems = [];
    int idCounter = 1;

    String nextId() => 'auto_${idCounter++}';

    // 1. 共通の基本持ち物 (Essentials & Toiletries & Gadgets)
    defaultItems.addAll([
      PackingItem(id: nextId(), name: '財布（現金・カード）', category: '必須', weightGrams: 150, count: 1),
      PackingItem(id: nextId(), name: '身分証明書・保険証', category: '必須', weightGrams: 50, count: 1),
      PackingItem(id: nextId(), name: 'スマートフォン', category: 'ガジェット', weightGrams: 200, count: 1),
      PackingItem(id: nextId(), name: 'スマホ充電器・ケーブル', category: 'ガジェット', weightGrams: 100, count: 1),
      PackingItem(id: nextId(), name: '歯ブラシセット', category: '洗面用具', weightGrams: 50, count: 1),
      PackingItem(id: nextId(), name: 'ティッシュ・ウェットティッシュ', category: '必須', weightGrams: 80, count: 1),
      PackingItem(id: nextId(), name: '常備薬', category: '必須', weightGrams: 50, count: 1),
    ]);

    // 2. 旅行日数に応じた衣類
    if (durationDays > 0) {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: '下着・インナー', category: '衣類', weightGrams: 80, count: durationDays),
        PackingItem(id: nextId(), name: '靴下', category: '衣類', weightGrams: 50, count: durationDays),
        PackingItem(id: nextId(), name: 'Tシャツ・トップス', category: '衣類', weightGrams: 150, count: (durationDays / 2).ceil()),
        PackingItem(id: nextId(), name: '部屋着（寝巻き）', category: '衣類', weightGrams: 300, count: 1),
      ]);
    }

    // 3. 旅行の目的に応じた持ち物
    if (purpose == '観光') {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: '歩きやすい靴', category: '衣類', weightGrams: 600, count: 1),
        PackingItem(id: nextId(), name: '折りたたみ傘', category: 'その他', weightGrams: 250, count: 1),
        PackingItem(id: nextId(), name: 'ガイドブック / 地図アプリ', category: 'その他', weightGrams: 100, count: 1),
        PackingItem(id: nextId(), name: 'モバイルバッテリー', category: 'ガジェット', weightGrams: 250, count: 1),
      ]);
    } else if (purpose == 'ビジネス') {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: 'ワイシャツ', category: '衣類', weightGrams: 200, count: durationDays),
        PackingItem(id: nextId(), name: '筆記用具・ノート', category: 'ビジネス', weightGrams: 150, count: 1),
        PackingItem(id: nextId(), name: 'ノートPC', category: 'ガジェット', weightGrams: 1300, count: 1),
        PackingItem(id: nextId(), name: '名刺入れ・名刺', category: 'ビジネス', weightGrams: 50, count: 1),
        PackingItem(id: nextId(), name: '仕事用書類', category: 'ビジネス', weightGrams: 300, count: 1),
      ]);
    } else if (purpose == 'アウトドア') {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: '虫よけスプレー', category: 'その他', weightGrams: 120, count: 1),
        PackingItem(id: nextId(), name: '日焼け止め', category: '洗面用具', weightGrams: 80, count: 1),
        PackingItem(id: nextId(), name: '懐中電灯・ヘッドランプ', category: 'ガジェット', weightGrams: 150, count: 1),
        PackingItem(id: nextId(), name: 'レインウェア（雨具）', category: '衣類', weightGrams: 400, count: 1),
        PackingItem(id: nextId(), name: 'タオル・フェイスタオル', category: '洗面用具', weightGrams: 100, count: 2),
      ]);
    }

    // 4. 気候に応じた持ち物
    if (climate == '暖かい') {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: 'サングラス', category: 'その他', weightGrams: 40, count: 1),
        PackingItem(id: nextId(), name: '帽子（日よけ）', category: '衣類', weightGrams: 80, count: 1),
        PackingItem(id: nextId(), name: 'サンダル', category: '衣類', weightGrams: 300, count: 1),
        PackingItem(id: nextId(), name: '薄手の羽織（エアコン対策）', category: '衣類', weightGrams: 200, count: 1),
      ]);
    } else if (climate == '寒い') {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: 'マフラー', category: '衣類', weightGrams: 150, count: 1),
        PackingItem(id: nextId(), name: '手袋', category: '衣類', weightGrams: 80, count: 1),
        PackingItem(id: nextId(), name: 'カイロ', category: 'その他', weightGrams: 40, count: durationDays * 2),
        PackingItem(id: nextId(), name: '厚手のコート・ジャケット', category: '衣類', weightGrams: 1000, count: 1),
      ]);
    } else if (climate == '雨') {
      defaultItems.addAll([
        PackingItem(id: nextId(), name: 'レインポンチョ / カッパ', category: '衣類', weightGrams: 250, count: 1),
        PackingItem(id: nextId(), name: '防水バッグカバー', category: 'その他', weightGrams: 100, count: 1),
        PackingItem(id: nextId(), name: 'ビニール袋（濡れ物用）', category: 'その他', weightGrams: 30, count: 5),
        PackingItem(id: nextId(), name: '速乾フェイスタオル', category: '洗面用具', weightGrams: 80, count: 1),
      ]);
    }

    return defaultItems;
  }
}
