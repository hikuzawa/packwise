import 'package:hive/hive.dart';
import 'packing_item.dart';

/// 旅行（トリップ）を表すデータモデルクラス。
class Trip {
  /// ユニークなID
  final String id;

  /// 旅行の名前（例: 「ハワイ旅行」「東京出張」）
  final String name;

  /// 出発日
  final DateTime departureDate;

  /// 旅行日数（日数）
  final int durationDays;

  /// 旅行の目的（例: 「観光」「出張」「アウトドア」など）
  final String purpose;

  /// 気候（例: 「暖かい」「寒い」「雨」など）
  final String climate;

  /// 制限重量（グラム単位。0の場合は制限なし）
  final int weightLimitGrams;

  /// 持ち物リスト
  final List<PackingItem> items;

  Trip({
    required this.id,
    required this.name,
    required this.departureDate,
    required this.durationDays,
    required this.purpose,
    required this.climate,
    required this.weightLimitGrams,
    required this.items,
  });

  /// コピー用のヘルパーメソッド
  Trip copyWith({
    String? id,
    String? name,
    DateTime? departureDate,
    int? durationDays,
    String? purpose,
    String? climate,
    int? weightLimitGrams,
    List<PackingItem>? items,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      departureDate: departureDate ?? this.departureDate,
      durationDays: durationDays ?? this.durationDays,
      purpose: purpose ?? this.purpose,
      climate: climate ?? this.climate,
      weightLimitGrams: weightLimitGrams ?? this.weightLimitGrams,
      items: items ?? this.items,
    );
  }
}

/// [Trip] 用の手動 Hive アダプター。
/// typeId: 1
class TripAdapter extends TypeAdapter<Trip> {
  @override
  final int typeId = 1;

  @override
  Trip read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Trip(
      id: fields[0] as String,
      name: fields[1] as String,
      departureDate: fields[2] as DateTime,
      durationDays: fields[3] as int,
      purpose: fields[4] as String,
      climate: fields[5] as String,
      weightLimitGrams: fields[6] as int,
      items: (fields[7] as List).cast<PackingItem>(),
    );
  }

  @override
  void write(BinaryWriter writer, Trip obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.departureDate)
      ..writeByte(3)
      ..write(obj.durationDays)
      ..writeByte(4)
      ..write(obj.purpose)
      ..writeByte(5)
      ..write(obj.climate)
      ..writeByte(6)
      ..write(obj.weightLimitGrams)
      ..writeByte(7)
      ..write(obj.items);
  }
}
