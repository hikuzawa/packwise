import 'package:flutter/foundation.dart';

import '../l10n/app_l10n.dart';
import '../models/packing_item.dart';
import '../models/packing_template.dart';
import '../models/trip.dart';
import '../services/db_service.dart';

/// Trip の集計メトリクスを提供する拡張。
extension TripMetrics on Trip {
  int get totalItemCount {
    var total = 0;
    for (final item in items) {
      total += item.count;
    }
    return total;
  }

  int get packedItemCount {
    var packed = 0;
    for (final item in items) {
      if (item.isPacked) {
        packed += item.count;
      }
    }
    return packed;
  }

  int get totalWeightGrams {
    var total = 0;
    for (final item in items) {
      total += item.weightGrams * item.count;
    }
    return total;
  }

  double get progress {
    final total = totalItemCount;
    return total == 0 ? 0.0 : packedItemCount / total;
  }

  int get progressPercent => (progress * 100).round();

  bool get isOverWeight =>
      weightLimitGrams > 0 && totalWeightGrams > weightLimitGrams;

  int get weightDeltaGrams => weightLimitGrams - totalWeightGrams;

  int daysUntilDeparture([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final dep =
        DateTime(departureDate.year, departureDate.month, departureDate.day);
    return dep.difference(today).inDays;
  }

  String countdownLabel([DateTime? now]) {
    return localizedCountdownLabel(AppL10n.ja, now);
  }

  String localizedCountdownLabel(AppL10n l10n, [DateTime? now]) {
    return l10n.countdownLabel(daysUntilDeparture(now));
  }
}

/// 旅行データとパッキングリストの状態管理を行う Provider。
class TripProvider extends ChangeNotifier {
  final DbService _dbService;

  List<Trip> _trips = [];

  TripProvider(this._dbService);

  /// 管理されている旅行データのリスト
  List<Trip> get trips => _trips;

  /// データベースから旅行データをロードする
  void loadTrips() {
    _trips = _dbService.getAllTrips();
    _sortTrips();
    notifyListeners();
  }

  void _sortTrips() {
    _trips.sort((a, b) => a.departureDate.compareTo(b.departureDate));
  }

  /// 旅行を追加する。自動的に初期の持ち物リストを生成して追加します。
  Future<void> addTrip({
    required String name,
    required DateTime departureDate,
    required int durationDays,
    required String purpose,
    required String climate,
    required int weightLimitGrams,
    bool isEnglish = false,
  }) async {
    await addTripAndReturn(
      name: name,
      departureDate: departureDate,
      durationDays: durationDays,
      purpose: purpose,
      climate: climate,
      weightLimitGrams: weightLimitGrams,
      isEnglish: isEnglish,
    );
  }

  /// 旅行を追加して作成された [Trip] を返す。
  Future<Trip> addTripAndReturn({
    required String name,
    required DateTime departureDate,
    required int durationDays,
    required String purpose,
    required String climate,
    required int weightLimitGrams,
    bool isEnglish = false,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final items = _generateDefaultItems(
      durationDays,
      purpose,
      climate,
      isEnglish: isEnglish,
    );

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
    _sortTrips();
    notifyListeners();

    await _dbService.saveTrip(newTrip);
    return newTrip;
  }

  /// テンプレートから新しい旅行を作成する。
  Future<Trip> createTripFromTemplate(
    PackingTemplate template, {
    required String name,
    required DateTime departureDate,
  }) async {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final clonedItems = [
      for (var i = 0; i < template.items.length; i++)
        template.items[i].copyWith(
          id: 'tpl_${ts}_$i',
          isPacked: false,
        ),
    ];

    final newTrip = Trip(
      id: ts.toString(),
      name: name,
      departureDate: departureDate,
      durationDays: template.durationDays,
      purpose: template.purpose,
      climate: template.climate,
      weightLimitGrams: template.weightLimitGrams,
      items: clonedItems,
    );

    _trips.add(newTrip);
    _sortTrips();
    notifyListeners();

    await _dbService.saveTrip(newTrip);
    return newTrip;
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
      _sortTrips();
      notifyListeners();
      await _dbService.saveTrip(updatedTrip);
    }
  }

  /// 旅行の制限重量を更新する。
  Future<void> updateWeightLimit(String tripId, int weightLimitGrams) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final updatedTrip =
          _trips[index].copyWith(weightLimitGrams: weightLimitGrams);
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
      final itemIndex =
          trip.items.indexWhere((item) => item.id == updatedItem.id);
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

  /// 持ち物の個数を増減する（最小値 1）。
  Future<void> updateItemCount(String tripId, String itemId, int delta) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final itemIndex = trip.items.indexWhere((item) => item.id == itemId);
      if (itemIndex != -1) {
        final item = trip.items[itemIndex];
        final nextCount = (item.count + delta).clamp(1, 99);
        if (nextCount == item.count) return;
        final updatedItems = List<PackingItem>.from(trip.items);
        updatedItems[itemIndex] = item.copyWith(count: nextCount);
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

  /// すべての旅行データを消去する。
  Future<void> clearAllTrips() async {
    _trips = [];
    notifyListeners();
    await _dbService.clearAll();
  }

  /// 自動生成されるアイテム件数（種類数）の見積もりを返す。
  static int estimateDefaultItemCount(
    int durationDays,
    String purpose,
    String climate,
  ) {
    return _generateDefaultItems(durationDays, purpose, climate).length;
  }

  /// 旅行日数、目的、気候に基づいて初期の持ち物リストを自動生成する。
  static List<PackingItem> _generateDefaultItems(
    int durationDays,
    String purpose,
    String climate, {
    bool isEnglish = false,
  }) {
    final List<PackingItem> defaultItems = [];
    var idCounter = 1;

    String nextId() => 'auto_${idCounter++}';
    String t(String ja, String en) => isEnglish ? en : ja;

    // 1. 共通の基本持ち物
    defaultItems.addAll([
      PackingItem(
        id: nextId(),
        name: t('財布（現金・カード）', 'Wallet (Cash & Cards)'),
        category: '必須',
        weightGrams: 150,
        count: 1,
      ),
      PackingItem(
        id: nextId(),
        name: t('身分証明書・保険証', 'ID / Insurance Card'),
        category: '必須',
        weightGrams: 50,
        count: 1,
      ),
      PackingItem(
        id: nextId(),
        name: t('スマートフォン', 'Smartphone'),
        category: 'ガジェット',
        weightGrams: 200,
        count: 1,
      ),
      PackingItem(
        id: nextId(),
        name: t('スマホ充電器・ケーブル', 'Phone Charger & Cable'),
        category: 'ガジェット',
        weightGrams: 100,
        count: 1,
      ),
      PackingItem(
        id: nextId(),
        name: t('歯ブラシセット', 'Toothbrush Set'),
        category: '洗面用具',
        weightGrams: 50,
        count: 1,
      ),
      PackingItem(
        id: nextId(),
        name: t('ティッシュ・ウェットティッシュ', 'Tissues & Wet Wipes'),
        category: '必須',
        weightGrams: 80,
        count: 1,
      ),
      PackingItem(
        id: nextId(),
        name: t('常備薬', 'Personal Medication'),
        category: '必須',
        weightGrams: 50,
        count: 1,
      ),
    ]);

    // 2. 旅行日数に応じた衣類
    if (durationDays > 0) {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('下着・インナー', 'Underwear'),
          category: '衣類',
          weightGrams: 80,
          count: durationDays,
        ),
        PackingItem(
          id: nextId(),
          name: t('靴下', 'Socks'),
          category: '衣類',
          weightGrams: 50,
          count: durationDays,
        ),
        PackingItem(
          id: nextId(),
          name: t('Tシャツ・トップス', 'T-Shirts / Tops'),
          category: '衣類',
          weightGrams: 150,
          count: (durationDays / 2).ceil(),
        ),
        PackingItem(
          id: nextId(),
          name: t('部屋着（寝巻き）', 'Sleepwear'),
          category: '衣類',
          weightGrams: 300,
          count: 1,
        ),
      ]);
    }

    // 3. 旅行の目的に応じた持ち物
    if (purpose == '観光') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('歩きやすい靴', 'Walking Shoes'),
          category: '衣類',
          weightGrams: 600,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('折りたたみ傘', 'Compact Umbrella'),
          category: 'その他',
          weightGrams: 250,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('ガイドブック / 地図アプリ', 'Guidebook / Offline Maps'),
          category: 'その他',
          weightGrams: 100,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('モバイルバッテリー', 'Power Bank'),
          category: 'ガジェット',
          weightGrams: 220,
          count: 1,
        ),
      ]);
    } else if (purpose == 'ビジネス' || purpose == '出張') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('ワイシャツ', 'Dress Shirts'),
          category: '衣類',
          weightGrams: 200,
          count: durationDays,
        ),
        PackingItem(
          id: nextId(),
          name: t('筆記用具・ノート', 'Notebook & Pen'),
          category: 'ビジネス',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('ノートPC', 'Laptop'),
          category: 'ガジェット',
          weightGrams: 1300,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('名刺入れ・名刺', 'Business Cards & Case'),
          category: 'ビジネス',
          weightGrams: 50,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('仕事用書類', 'Work Documents'),
          category: 'ビジネス',
          weightGrams: 300,
          count: 1,
        ),
      ]);
    } else if (purpose == 'アウトドア') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('虫よけスプレー', 'Insect Repellent'),
          category: 'その他',
          weightGrams: 120,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('日焼け止め', 'Sunscreen'),
          category: '洗面用具',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('懐中電灯・ヘッドランプ', 'Flashlight / Headlamp'),
          category: 'ガジェット',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('レインウェア（雨具）', 'Rain Jacket'),
          category: '衣類',
          weightGrams: 400,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('タオル・フェイスタオル', 'Quick-Dry Towels'),
          category: '洗面用具',
          weightGrams: 100,
          count: 2,
        ),
      ]);
    } else if (purpose == '帰省') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('手土産・お土産', 'Host Gift / Souvenirs'),
          category: 'その他',
          weightGrams: 600,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('モバイルバッテリー', 'Power Bank'),
          category: 'ガジェット',
          weightGrams: 220,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('自宅の鍵', 'House Keys'),
          category: '必須',
          weightGrams: 60,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('エコバッグ（荷物増加用）', 'Foldable Tote Bag'),
          category: 'その他',
          weightGrams: 70,
          count: 1,
        ),
      ]);
    }

    // 4. 気候に応じた持ち物
    if (climate == '暖かい') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('サングラス', 'Sunglasses'),
          category: 'その他',
          weightGrams: 40,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('帽子（日よけ）', 'Sun Hat / Cap'),
          category: '衣類',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('サンダル', 'Sandals'),
          category: '衣類',
          weightGrams: 300,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('薄手の羽織（エアコン対策）', 'Light Layer (for AC)'),
          category: '衣類',
          weightGrams: 200,
          count: 1,
        ),
      ]);
    } else if (climate == '涼しい') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('薄手の長袖・カーディガン', 'Long-Sleeve / Cardigan'),
          category: '衣類',
          weightGrams: 280,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('ライトジャケット・パーカー', 'Light Jacket / Hoodie'),
          category: '衣類',
          weightGrams: 480,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('ストール（朝晩対策）', 'Light Scarf / Wrap'),
          category: '衣類',
          weightGrams: 120,
          count: 1,
        ),
      ]);
    } else if (climate == '寒い') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('マフラー', 'Winter Scarf'),
          category: '衣類',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('手袋', 'Gloves'),
          category: '衣類',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('カイロ', 'Hand Warmers'),
          category: 'その他',
          weightGrams: 40,
          count: durationDays * 2,
        ),
        PackingItem(
          id: nextId(),
          name: t('厚手のコート・ジャケット', 'Heavy Coat / Jacket'),
          category: '衣類',
          weightGrams: 1000,
          count: 1,
        ),
      ]);
    } else if (climate == '雨') {
      defaultItems.addAll([
        PackingItem(
          id: nextId(),
          name: t('レインポンチョ / カッパ', 'Rain Poncho'),
          category: '衣類',
          weightGrams: 250,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('防水バッグカバー', 'Waterproof Bag Cover'),
          category: 'その他',
          weightGrams: 100,
          count: 1,
        ),
        PackingItem(
          id: nextId(),
          name: t('ビニール袋（濡れ物用）', 'Ziplock / Wet Bags'),
          category: 'その他',
          weightGrams: 30,
          count: 5,
        ),
        PackingItem(
          id: nextId(),
          name: t('速乾フェイスタオル', 'Quick-Dry Face Towel'),
          category: '洗面用具',
          weightGrams: 80,
          count: 1,
        ),
      ]);
    }

    return defaultItems;
  }
}
