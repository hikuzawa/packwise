import 'package:flutter/material.dart';
import '../models/packing_item.dart';
import '../models/packing_template.dart';

/// 持ち物カテゴリ定義。
const List<String> kPackingCategories = [
  '必須',
  '衣類',
  '洗面用具',
  'ガジェット',
  'ビジネス',
  'その他',
];

IconData categoryIcon(String category) {
  switch (category) {
    case '必須':
      return Icons.verified_user_outlined;
    case '衣類':
      return Icons.checkroom_outlined;
    case '洗面用具':
      return Icons.soap_outlined;
    case 'ガジェット':
      return Icons.devices_other_outlined;
    case 'ビジネス':
      return Icons.work_outline;
    default:
      return Icons.inventory_2_outlined;
  }
}

/// 旅行の目的選択肢。
class PurposeOption {
  final String value;
  final String label;
  final IconData icon;

  const PurposeOption({
    required this.value,
    required this.label,
    required this.icon,
  });
}

const List<PurposeOption> kPurposeOptions = [
  PurposeOption(value: '観光', label: '観光', icon: Icons.photo_camera_outlined),
  PurposeOption(value: '出張', label: '出張', icon: Icons.business_center_outlined),
  PurposeOption(value: 'アウトドア', label: 'アウトドア', icon: Icons.terrain_outlined),
  PurposeOption(value: '帰省', label: '帰省', icon: Icons.home_outlined),
];

/// 現地の気候選択肢。
class ClimateOption {
  final String value;
  final String label;
  final IconData icon;

  const ClimateOption({
    required this.value,
    required this.label,
    required this.icon,
  });
}

const List<ClimateOption> kClimateOptions = [
  ClimateOption(value: '暖かい', label: '暖かい', icon: Icons.wb_sunny_outlined),
  ClimateOption(value: '涼しい', label: '涼しい', icon: Icons.air),
  ClimateOption(value: '寒い', label: '寒い', icon: Icons.ac_unit),
  ClimateOption(value: '雨', label: '雨', icon: Icons.umbrella_outlined),
];

/// 重量制限プリセット。
class WeightLimitPreset {
  final String label;
  final String displayWeight;
  final int grams;

  const WeightLimitPreset({
    required this.label,
    required this.displayWeight,
    required this.grams,
  });
}

const List<WeightLimitPreset> kWeightLimitPresets = [
  WeightLimitPreset(label: 'LCC機内', displayWeight: '7 kg', grams: 7000),
  WeightLimitPreset(label: '一般機内', displayWeight: '10 kg', grams: 10000),
  WeightLimitPreset(label: '預け入れ', displayWeight: '20 kg', grams: 20000),
  WeightLimitPreset(label: '制限なし', displayWeight: '∞', grams: 0),
];

/// よくある持ち物の重さ目安プリセット。
class ItemWeightPreset {
  final String name;
  final String category;
  final int weightGrams;
  final String chipLabel;

  const ItemWeightPreset({
    required this.name,
    required this.category,
    required this.weightGrams,
    required this.chipLabel,
  });
}

const List<ItemWeightPreset> kItemWeightPresets = [
  ItemWeightPreset(
    name: 'Tシャツ',
    category: '衣類',
    weightGrams: 180,
    chipLabel: 'Tシャツ 180g',
  ),
  ItemWeightPreset(
    name: 'パーカー',
    category: '衣類',
    weightGrams: 500,
    chipLabel: 'パーカー 500g',
  ),
  ItemWeightPreset(
    name: 'ノートPC',
    category: 'ガジェット',
    weightGrams: 1300,
    chipLabel: 'ノートPC 1.3kg',
  ),
  ItemWeightPreset(
    name: '充電器',
    category: 'ガジェット',
    weightGrams: 150,
    chipLabel: '充電器 150g',
  ),
  ItemWeightPreset(
    name: 'モバイルバッテリー',
    category: 'ガジェット',
    weightGrams: 220,
    chipLabel: 'モバイルバッテリー 220g',
  ),
  ItemWeightPreset(
    name: '折りたたみ傘',
    category: 'その他',
    weightGrams: 250,
    chipLabel: '折りたたみ傘 250g',
  ),
  ItemWeightPreset(
    name: '歯ブラシセット',
    category: '洗面用具',
    weightGrams: 50,
    chipLabel: '歯ブラシ 50g',
  ),
  ItemWeightPreset(
    name: '下着',
    category: '衣類',
    weightGrams: 80,
    chipLabel: '下着 80g',
  ),
];

/// 初回起動時に投入するスターターテンプレート（3件）。
List<PackingTemplate> buildStarterTemplates() {
  return [
    PackingTemplate(
      id: 'tpl_business_1n',
      name: '国内1泊出張',
      tag: '出張',
      durationDays: 2,
      purpose: '出張',
      climate: '涼しい',
      weightLimitGrams: 10000,
      isBuiltIn: true,
      items: [
        PackingItem(id: 'b1', name: '財布（現金・カード）', category: '必須', weightGrams: 150, count: 1),
        PackingItem(id: 'b2', name: '身分証明書・保険証', category: '必須', weightGrams: 50, count: 1),
        PackingItem(id: 'b3', name: 'スマートフォン', category: 'ガジェット', weightGrams: 200, count: 1),
        PackingItem(id: 'b4', name: 'スマホ充電器・ケーブル', category: 'ガジェット', weightGrams: 150, count: 1),
        PackingItem(id: 'b5', name: 'モバイルバッテリー', category: 'ガジェット', weightGrams: 220, count: 1),
        PackingItem(id: 'b6', name: 'ノートPC', category: 'ガジェット', weightGrams: 1300, count: 1),
        PackingItem(id: 'b7', name: 'ノートPC充電器', category: 'ガジェット', weightGrams: 250, count: 1),
        PackingItem(id: 'b8', name: 'ワイシャツ', category: '衣類', weightGrams: 200, count: 2),
        PackingItem(id: 'b9', name: '下着・インナー', category: '衣類', weightGrams: 80, count: 2),
        PackingItem(id: 'b10', name: '靴下', category: '衣類', weightGrams: 50, count: 2),
        PackingItem(id: 'b11', name: '部屋着（寝巻き）', category: '衣類', weightGrams: 300, count: 1),
        PackingItem(id: 'b12', name: '歯ブラシセット', category: '洗面用具', weightGrams: 50, count: 1),
        PackingItem(id: 'b13', name: '名刺入れ・名刺', category: 'ビジネス', weightGrams: 50, count: 1),
        PackingItem(id: 'b14', name: '仕事用書類・ノート', category: 'ビジネス', weightGrams: 420, count: 1),
      ],
    ),
    PackingTemplate(
      id: 'tpl_lcc_7kg',
      name: '海外LCC 7kg',
      tag: 'LCC機内',
      durationDays: 4,
      purpose: '観光',
      climate: '暖かい',
      weightLimitGrams: 7000,
      isBuiltIn: true,
      items: [
        PackingItem(id: 'l1', name: 'パスポート・航空券', category: '必須', weightGrams: 80, count: 1),
        PackingItem(id: 'l2', name: '財布・海外用カード', category: '必須', weightGrams: 150, count: 1),
        PackingItem(id: 'l3', name: '常備薬・絆創膏', category: '必須', weightGrams: 60, count: 1),
        PackingItem(id: 'l4', name: 'ティッシュ・ウェットティッシュ', category: '必須', weightGrams: 80, count: 1),
        PackingItem(id: 'l5', name: '変換プラグ', category: 'ガジェット', weightGrams: 120, count: 1),
        PackingItem(id: 'l6', name: 'スマートフォン', category: 'ガジェット', weightGrams: 200, count: 1),
        PackingItem(id: 'l7', name: '充電器・ケーブル', category: 'ガジェット', weightGrams: 150, count: 1),
        PackingItem(id: 'l8', name: 'モバイルバッテリー', category: 'ガジェット', weightGrams: 220, count: 1),
        PackingItem(id: 'l9', name: 'イヤホン', category: 'ガジェット', weightGrams: 60, count: 1),
        PackingItem(id: 'l10', name: 'Tシャツ', category: '衣類', weightGrams: 180, count: 3),
        PackingItem(id: 'l11', name: '下着・インナー', category: '衣類', weightGrams: 80, count: 4),
        PackingItem(id: 'l12', name: '靴下', category: '衣類', weightGrams: 50, count: 4),
        PackingItem(id: 'l13', name: '薄手の羽織・パーカー', category: '衣類', weightGrams: 500, count: 1),
        PackingItem(id: 'l14', name: 'ボトムス（予備）', category: '衣類', weightGrams: 450, count: 1),
        PackingItem(id: 'l15', name: '部屋着', category: '衣類', weightGrams: 300, count: 1),
        PackingItem(id: 'l16', name: '衣類圧縮ポーチ', category: 'その他', weightGrams: 150, count: 1),
        PackingItem(id: 'l17', name: '歯ブラシセット', category: '洗面用具', weightGrams: 50, count: 1),
        PackingItem(id: 'l18', name: '液体トラベルボトル', category: '洗面用具', weightGrams: 220, count: 1),
        PackingItem(id: 'l19', name: '日焼け止め', category: '洗面用具', weightGrams: 80, count: 1),
        PackingItem(id: 'l20', name: '折りたたみ傘', category: 'その他', weightGrams: 250, count: 1),
        PackingItem(id: 'l21', name: 'エコバッグ', category: 'その他', weightGrams: 70, count: 1),
        PackingItem(id: 'l22', name: '機内持ち込みバッグ本体', category: 'その他', weightGrams: 1900, count: 1),
      ],
    ),
    PackingTemplate(
      id: 'tpl_emergency',
      name: '防災リュック',
      tag: '常備・防災',
      durationDays: 3,
      purpose: 'アウトドア',
      climate: '雨',
      weightLimitGrams: 0,
      isBuiltIn: true,
      items: [
        PackingItem(id: 'e1', name: '飲料水（500ml）', category: '必須', weightGrams: 500, count: 3),
        PackingItem(id: 'e2', name: '非常食（アルファ米・バー）', category: '必須', weightGrams: 180, count: 3),
        PackingItem(id: 'e3', name: '現金・身分証コピー', category: '必須', weightGrams: 80, count: 1),
        PackingItem(id: 'e4', name: '常備薬・救急セット', category: '必須', weightGrams: 200, count: 1),
        PackingItem(id: 'e5', name: 'ホイッスル（笛）', category: '必須', weightGrams: 20, count: 1),
        PackingItem(id: 'e6', name: 'モバイルバッテリー', category: 'ガジェット', weightGrams: 220, count: 1),
        PackingItem(id: 'e7', name: '充電ケーブル・アダプタ', category: 'ガジェット', weightGrams: 100, count: 1),
        PackingItem(id: 'e8', name: '懐中電灯・ヘッドランプ', category: 'ガジェット', weightGrams: 150, count: 1),
        PackingItem(id: 'e9', name: '乾電池（予備）', category: 'ガジェット', weightGrams: 120, count: 1),
        PackingItem(id: 'e10', name: '携帯ラジオ', category: 'ガジェット', weightGrams: 180, count: 1),
        PackingItem(id: 'e11', name: 'レインコート', category: '衣類', weightGrams: 250, count: 1),
        PackingItem(id: 'e12', name: '軍手・作業手袋', category: '衣類', weightGrams: 80, count: 1),
        PackingItem(id: 'e13', name: '下着・靴下セット', category: '衣類', weightGrams: 130, count: 2),
        PackingItem(id: 'e14', name: '防寒アルミシート', category: 'その他', weightGrams: 70, count: 2),
        PackingItem(id: 'e15', name: 'タオル・手ぬぐい', category: '洗面用具', weightGrams: 100, count: 2),
        PackingItem(id: 'e16', name: 'ウェットティッシュ・歯磨きシート', category: '洗面用具', weightGrams: 150, count: 1),
        PackingItem(id: 'e17', name: '携帯トイレ（セット）', category: '洗面用具', weightGrams: 120, count: 2),
        PackingItem(id: 'e18', name: 'マスク・ビニール袋', category: '洗面用具', weightGrams: 80, count: 1),
        PackingItem(id: 'e19', name: 'リュック本体', category: 'その他', weightGrams: 600, count: 1),
      ],
    ),
  ];
}
