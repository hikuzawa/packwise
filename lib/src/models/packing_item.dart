import 'package:hive/hive.dart';

/// 持ち物（アイテム）を表すデータモデルクラス。
class PackingItem {
  /// ユニークなID
  final String id;

  /// アイテムの名前
  final String name;

  /// カテゴリ（例: 衣類、ガジェット、洗面用具など）
  final String category;

  /// 重さ（グラム単位）
  final int weightGrams;

  /// 個数
  final int count;

  /// パッキング済みかどうか
  final bool isPacked;

  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.weightGrams,
    required this.count,
    this.isPacked = false,
  });

  /// コピー用のヘルパーメソッド
  PackingItem copyWith({
    String? id,
    String? name,
    String? category,
    int? weightGrams,
    int? count,
    bool? isPacked,
  }) {
    return PackingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      weightGrams: weightGrams ?? this.weightGrams,
      count: count ?? this.count,
      isPacked: isPacked ?? this.isPacked,
    );
  }
}

/// [PackingItem] 用の手動 Hive アダプター。
/// typeId: 0
class PackingItemAdapter extends TypeAdapter<PackingItem> {
  @override
  final int typeId = 0;

  @override
  PackingItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PackingItem(
      id: fields[0] as String,
      name: fields[1] as String,
      category: fields[2] as String,
      weightGrams: fields[3] as int,
      count: fields[4] as int,
      isPacked: fields[5] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, PackingItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.weightGrams)
      ..writeByte(4)
      ..write(obj.count)
      ..writeByte(5)
      ..write(obj.isPacked);
  }
}
