import 'package:flutter/material.dart';

import '../l10n/app_l10n.dart';
import '../models/packing_item.dart';
import '../models/packing_template.dart';

/// 持ち物カテゴリ定義（内部キーは日本語で統一し、表示時に AppL10n で変換する）。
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
  final String nameEn;
  final String category;
  final int weightGrams;
  final String chipLabel;
  final String chipLabelEn;

  const ItemWeightPreset({
    required this.name,
    required this.nameEn,
    required this.category,
    required this.weightGrams,
    required this.chipLabel,
    required this.chipLabelEn,
  });

  String localizedName(AppL10n l10n) => l10n.isEnglish ? nameEn : name;
  String localizedChipLabel(AppL10n l10n) =>
      l10n.isEnglish ? chipLabelEn : chipLabel;
}

const List<ItemWeightPreset> kItemWeightPresets = [
  ItemWeightPreset(
    name: 'Tシャツ',
    nameEn: 'T-Shirt',
    category: '衣類',
    weightGrams: 180,
    chipLabel: 'Tシャツ 180g',
    chipLabelEn: 'T-Shirt 180g',
  ),
  ItemWeightPreset(
    name: 'パーカー',
    nameEn: 'Hoodie',
    category: '衣類',
    weightGrams: 500,
    chipLabel: 'パーカー 500g',
    chipLabelEn: 'Hoodie 500g',
  ),
  ItemWeightPreset(
    name: 'ノートPC',
    nameEn: 'Laptop',
    category: 'ガジェット',
    weightGrams: 1300,
    chipLabel: 'ノートPC 1.3kg',
    chipLabelEn: 'Laptop 1.3kg',
  ),
  ItemWeightPreset(
    name: '充電器',
    nameEn: 'Charger',
    category: 'ガジェット',
    weightGrams: 150,
    chipLabel: '充電器 150g',
    chipLabelEn: 'Charger 150g',
  ),
  ItemWeightPreset(
    name: 'モバイルバッテリー',
    nameEn: 'Power Bank',
    category: 'ガジェット',
    weightGrams: 220,
    chipLabel: 'モバイルバッテリー 220g',
    chipLabelEn: 'Power Bank 220g',
  ),
  ItemWeightPreset(
    name: '折りたたみ傘',
    nameEn: 'Compact Umbrella',
    category: 'その他',
    weightGrams: 250,
    chipLabel: '折りたたみ傘 250g',
    chipLabelEn: 'Umbrella 250g',
  ),
  ItemWeightPreset(
    name: '歯ブラシセット',
    nameEn: 'Toothbrush Set',
    category: '洗面用具',
    weightGrams: 50,
    chipLabel: '歯ブラシ 50g',
    chipLabelEn: 'Toothbrush 50g',
  ),
  ItemWeightPreset(
    name: '下着',
    nameEn: 'Underwear',
    category: '衣類',
    weightGrams: 80,
    chipLabel: '下着 80g',
    chipLabelEn: 'Underwear 80g',
  ),
];

/// 初回起動時に投入するスターターテンプレート（3件）。
List<PackingTemplate> buildStarterTemplates({bool isEnglish = false}) {
  String t(String ja, String en) => isEnglish ? en : ja;

  return [
    PackingTemplate(
      id: 'tpl_business_1n',
      name: t('国内1泊出張', '1-Night Business Trip'),
      tag: t('出張', 'Business'),
      durationDays: 2,
      purpose: '出張',
      climate: '涼しい',
      weightLimitGrams: 10000,
      isBuiltIn: true,
      items: [
        PackingItem(
          id: 'b1',
          name: t('財布（現金・カード）', 'Wallet (Cash & Cards)'),
          category: '必須',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'b2',
          name: t('身分証明書・保険証', 'ID / Insurance Card'),
          category: '必須',
          weightGrams: 50,
          count: 1,
        ),
        PackingItem(
          id: 'b3',
          name: t('スマートフォン', 'Smartphone'),
          category: 'ガジェット',
          weightGrams: 200,
          count: 1,
        ),
        PackingItem(
          id: 'b4',
          name: t('スマホ充電器・ケーブル', 'Phone Charger & Cable'),
          category: 'ガジェット',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'b5',
          name: t('モバイルバッテリー', 'Power Bank'),
          category: 'ガジェット',
          weightGrams: 220,
          count: 1,
        ),
        PackingItem(
          id: 'b6',
          name: t('ノートPC', 'Laptop'),
          category: 'ガジェット',
          weightGrams: 1300,
          count: 1,
        ),
        PackingItem(
          id: 'b7',
          name: t('ノートPC充電器', 'Laptop Charger'),
          category: 'ガジェット',
          weightGrams: 250,
          count: 1,
        ),
        PackingItem(
          id: 'b8',
          name: t('ワイシャツ', 'Dress Shirts'),
          category: '衣類',
          weightGrams: 200,
          count: 2,
        ),
        PackingItem(
          id: 'b9',
          name: t('下着・インナー', 'Underwear'),
          category: '衣類',
          weightGrams: 80,
          count: 2,
        ),
        PackingItem(
          id: 'b10',
          name: t('靴下', 'Socks'),
          category: '衣類',
          weightGrams: 50,
          count: 2,
        ),
        PackingItem(
          id: 'b11',
          name: t('部屋着（寝巻き）', 'Sleepwear'),
          category: '衣類',
          weightGrams: 300,
          count: 1,
        ),
        PackingItem(
          id: 'b12',
          name: t('歯ブラシセット', 'Toothbrush Set'),
          category: '洗面用具',
          weightGrams: 50,
          count: 1,
        ),
        PackingItem(
          id: 'b13',
          name: t('名刺入れ・名刺', 'Business Cards & Case'),
          category: 'ビジネス',
          weightGrams: 50,
          count: 1,
        ),
        PackingItem(
          id: 'b14',
          name: t('仕事用書類・ノート', 'Work Documents & Notebook'),
          category: 'ビジネス',
          weightGrams: 420,
          count: 1,
        ),
      ],
    ),
    PackingTemplate(
      id: 'tpl_lcc_7kg',
      name: t('海外LCC 7kg', 'LCC 7kg Carry-On'),
      tag: t('LCC機内', 'LCC Carry-on'),
      durationDays: 4,
      purpose: '観光',
      climate: '暖かい',
      weightLimitGrams: 7000,
      isBuiltIn: true,
      items: [
        PackingItem(
          id: 'l1',
          name: t('パスポート・航空券', 'Passport & Boarding Pass'),
          category: '必須',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: 'l2',
          name: t('財布・海外用カード', 'Wallet & Travel Cards'),
          category: '必須',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'l3',
          name: t('常備薬・絆創膏', 'Medication & Bandages'),
          category: '必須',
          weightGrams: 60,
          count: 1,
        ),
        PackingItem(
          id: 'l4',
          name: t('ティッシュ・ウェットティッシュ', 'Tissues & Wet Wipes'),
          category: '必須',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: 'l5',
          name: t('変換プラグ', 'Universal Power Adapter'),
          category: 'ガジェット',
          weightGrams: 120,
          count: 1,
        ),
        PackingItem(
          id: 'l6',
          name: t('スマートフォン', 'Smartphone'),
          category: 'ガジェット',
          weightGrams: 200,
          count: 1,
        ),
        PackingItem(
          id: 'l7',
          name: t('充電器・ケーブル', 'Charger & Cables'),
          category: 'ガジェット',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'l8',
          name: t('モバイルバッテリー', 'Power Bank'),
          category: 'ガジェット',
          weightGrams: 220,
          count: 1,
        ),
        PackingItem(
          id: 'l9',
          name: t('イヤホン', 'Earbuds / Headphones'),
          category: 'ガジェット',
          weightGrams: 60,
          count: 1,
        ),
        PackingItem(
          id: 'l10',
          name: t('Tシャツ', 'T-Shirts'),
          category: '衣類',
          weightGrams: 180,
          count: 3,
        ),
        PackingItem(
          id: 'l11',
          name: t('下着・インナー', 'Underwear'),
          category: '衣類',
          weightGrams: 80,
          count: 4,
        ),
        PackingItem(
          id: 'l12',
          name: t('靴下', 'Socks'),
          category: '衣類',
          weightGrams: 50,
          count: 4,
        ),
        PackingItem(
          id: 'l13',
          name: t('薄手の羽織・パーカー', 'Light Hoodie / Layer'),
          category: '衣類',
          weightGrams: 500,
          count: 1,
        ),
        PackingItem(
          id: 'l14',
          name: t('ボトムス（予備）', 'Extra Pants / Shorts'),
          category: '衣類',
          weightGrams: 450,
          count: 1,
        ),
        PackingItem(
          id: 'l15',
          name: t('部屋着', 'Sleepwear'),
          category: '衣類',
          weightGrams: 300,
          count: 1,
        ),
        PackingItem(
          id: 'l16',
          name: t('衣類圧縮ポーチ', 'Compression Packing Cubes'),
          category: 'その他',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'l17',
          name: t('歯ブラシセット', 'Toothbrush Set'),
          category: '洗面用具',
          weightGrams: 50,
          count: 1,
        ),
        PackingItem(
          id: 'l18',
          name: t('液体トラベルボトル', 'TSA Travel Liquid Bottles'),
          category: '洗面用具',
          weightGrams: 220,
          count: 1,
        ),
        PackingItem(
          id: 'l19',
          name: t('日焼け止め', 'Sunscreen'),
          category: '洗面用具',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: 'l20',
          name: t('折りたたみ傘', 'Compact Umbrella'),
          category: 'その他',
          weightGrams: 250,
          count: 1,
        ),
        PackingItem(
          id: 'l21',
          name: t('エコバッグ', 'Foldable Tote Bag'),
          category: 'その他',
          weightGrams: 70,
          count: 1,
        ),
        PackingItem(
          id: 'l22',
          name: t('機内持ち込みバッグ本体', 'Carry-On Bag (Empty)'),
          category: 'その他',
          weightGrams: 1900,
          count: 1,
        ),
      ],
    ),
    PackingTemplate(
      id: 'tpl_emergency',
      name: t('防災リュック', 'Emergency Go-Bag'),
      tag: t('常備・防災', 'Emergency'),
      durationDays: 3,
      purpose: 'アウトドア',
      climate: '雨',
      weightLimitGrams: 0,
      isBuiltIn: true,
      items: [
        PackingItem(
          id: 'e1',
          name: t('飲料水（500ml）', 'Drinking Water (500ml)'),
          category: '必須',
          weightGrams: 500,
          count: 3,
        ),
        PackingItem(
          id: 'e2',
          name: t('非常食（アルファ米・バー）', 'Emergency Food Rations'),
          category: '必須',
          weightGrams: 180,
          count: 3,
        ),
        PackingItem(
          id: 'e3',
          name: t('現金・身分証コピー', 'Cash & ID Copies'),
          category: '必須',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: 'e4',
          name: t('常備薬・救急セット', 'First-Aid Kit & Medication'),
          category: '必須',
          weightGrams: 200,
          count: 1,
        ),
        PackingItem(
          id: 'e5',
          name: t('ホイッスル（笛）', 'Emergency Whistle'),
          category: '必須',
          weightGrams: 20,
          count: 1,
        ),
        PackingItem(
          id: 'e6',
          name: t('モバイルバッテリー', 'Power Bank'),
          category: 'ガジェット',
          weightGrams: 220,
          count: 1,
        ),
        PackingItem(
          id: 'e7',
          name: t('充電ケーブル・アダプタ', 'Charging Cable & Adapter'),
          category: 'ガジェット',
          weightGrams: 100,
          count: 1,
        ),
        PackingItem(
          id: 'e8',
          name: t('懐中電灯・ヘッドランプ', 'Flashlight / Headlamp'),
          category: 'ガジェット',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'e9',
          name: t('乾電池（予備）', 'Spare Batteries'),
          category: 'ガジェット',
          weightGrams: 120,
          count: 1,
        ),
        PackingItem(
          id: 'e10',
          name: t('携帯ラジオ', 'Portable Radio'),
          category: 'ガジェット',
          weightGrams: 180,
          count: 1,
        ),
        PackingItem(
          id: 'e11',
          name: t('レインコート', 'Rain Poncho'),
          category: '衣類',
          weightGrams: 250,
          count: 1,
        ),
        PackingItem(
          id: 'e12',
          name: t('軍手・作業手袋', 'Work Gloves'),
          category: '衣類',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: 'e13',
          name: t('下着・靴下セット', 'Underwear & Socks Set'),
          category: '衣類',
          weightGrams: 130,
          count: 2,
        ),
        PackingItem(
          id: 'e14',
          name: t('防寒アルミシート', 'Thermal Foil Blanket'),
          category: 'その他',
          weightGrams: 70,
          count: 2,
        ),
        PackingItem(
          id: 'e15',
          name: t('タオル・手ぬぐい', 'Compact Towels'),
          category: '洗面用具',
          weightGrams: 100,
          count: 2,
        ),
        PackingItem(
          id: 'e16',
          name: t('ウェットティッシュ・歯磨きシート', 'Wet Wipes & Dental Wipes'),
          category: '洗面用具',
          weightGrams: 150,
          count: 1,
        ),
        PackingItem(
          id: 'e17',
          name: t('携帯トイレ（セット）', 'Portable Toilet Bags'),
          category: '洗面用具',
          weightGrams: 120,
          count: 2,
        ),
        PackingItem(
          id: 'e18',
          name: t('マスク・ビニール袋', 'Face Masks & Plastic Bags'),
          category: '洗面用具',
          weightGrams: 80,
          count: 1,
        ),
        PackingItem(
          id: 'e19',
          name: t('リュック本体', 'Backpack (Empty)'),
          category: 'その他',
          weightGrams: 600,
          count: 1,
        ),
      ],
    ),
  ];
}

/// 組み込みスターターテンプレートを現在の表示言語へ動的にローカライズする。
PackingTemplate localizeTemplate(PackingTemplate template, AppL10n l10n) {
  if (!template.isBuiltIn) {
    final localizedTag = l10n.templateTagLabel(template.tag);
    if (localizedTag == template.tag) return template;
    return template.copyWith(tag: localizedTag);
  }
  final builtIns = buildStarterTemplates(isEnglish: l10n.isEnglish);
  for (final candidate in builtIns) {
    if (candidate.id == template.id) {
      return candidate;
    }
  }
  return template;
}
