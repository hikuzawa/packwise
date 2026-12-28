import 'package:hive/hive.dart';
import 'packing_item.dart';

/// 再利用可能な持ち物テンプレートモデル。
class PackingTemplate {
  final String id;
  final String name;
  final String tag;
  final int durationDays;
  final String purpose;
  final String climate;
  final int weightLimitGrams;
  final List<PackingItem> items;
  final bool isBuiltIn;

  const PackingTemplate({
    required this.id,
    required this.name,
    required this.tag,
    required this.durationDays,
    required this.purpose,
    required this.climate,
    required this.weightLimitGrams,
    required this.items,
    this.isBuiltIn = false,
  });

  int get totalWeightGrams {
    var total = 0;
    for (final item in items) {
      total += item.weightGrams * item.count;
    }
    return total;
  }

  int get totalItemCount => items.length;

  PackingTemplate copyWith({
    String? id,
    String? name,
    String? tag,
    int? durationDays,
    String? purpose,
    String? climate,
    int? weightLimitGrams,
    List<PackingItem>? items,
    bool? isBuiltIn,
  }) {
    return PackingTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      tag: tag ?? this.tag,
      durationDays: durationDays ?? this.durationDays,
      purpose: purpose ?? this.purpose,
      climate: climate ?? this.climate,
      weightLimitGrams: weightLimitGrams ?? this.weightLimitGrams,
      items: items ?? this.items,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }
}

/// [PackingTemplate] 用の手動 Hive アダプター。
/// typeId: 2（PackingItem=0, Trip=1 と重複しない）
class PackingTemplateAdapter extends TypeAdapter<PackingTemplate> {
  @override
  final int typeId = 2;

  @override
  PackingTemplate read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PackingTemplate(
      id: fields[0] as String,
      name: fields[1] as String,
      tag: fields[2] as String? ?? 'カスタム',
      durationDays: fields[3] as int? ?? 2,
      purpose: fields[4] as String? ?? '観光',
      climate: fields[5] as String? ?? '暖かい',
      weightLimitGrams: fields[6] as int? ?? 0,
      items: (fields[7] as List?)?.cast<PackingItem>() ?? const [],
      isBuiltIn: fields[8] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, PackingTemplate obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.tag)
      ..writeByte(3)
      ..write(obj.durationDays)
      ..writeByte(4)
      ..write(obj.purpose)
      ..writeByte(5)
      ..write(obj.climate)
      ..writeByte(6)
      ..write(obj.weightLimitGrams)
      ..writeByte(7)
      ..write(obj.items)
      ..writeByte(8)
      ..write(obj.isBuiltIn);
  }
}
