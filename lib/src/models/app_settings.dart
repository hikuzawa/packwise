import 'dart:ui';

import '../l10n/app_l10n.dart';

/// 重量表示の単位設定。
enum WeightUnit { metric, imperial }

/// アプリの表示言語設定。
enum AppLanguage {
  system,
  ja,
  en;

  Locale? get locale {
    switch (this) {
      case AppLanguage.system:
        return null;
      case AppLanguage.ja:
        return const Locale('ja');
      case AppLanguage.en:
        return const Locale('en');
    }
  }
}

/// アプリ設定（Hive の軽量ボックスへ保存）。
class AppSettings {
  static const double _gramsPerPound = 453.59237;
  static const double _gramsPerOunce = 28.349523125;

  final WeightUnit weightUnit;
  final int defaultWeightLimitGrams;
  final bool hapticsEnabled;
  final bool isPro;
  final AppLanguage appLanguage;

  const AppSettings({
    this.weightUnit = WeightUnit.metric,
    this.defaultWeightLimitGrams = 7000,
    this.hapticsEnabled = true,
    this.isPro = false,
    this.appLanguage = AppLanguage.system,
  });

  AppSettings copyWith({
    WeightUnit? weightUnit,
    int? defaultWeightLimitGrams,
    bool? hapticsEnabled,
    bool? isPro,
    AppLanguage? appLanguage,
  }) {
    return AppSettings(
      weightUnit: weightUnit ?? this.weightUnit,
      defaultWeightLimitGrams:
          defaultWeightLimitGrams ?? this.defaultWeightLimitGrams,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      isPro: isPro ?? this.isPro,
      appLanguage: appLanguage ?? this.appLanguage,
    );
  }

  /// 総重量などを読みやすい文字列へ整形する。
  String formatWeight(int grams, {int decimals = 2}) {
    if (weightUnit == WeightUnit.imperial) {
      final lbs = grams / _gramsPerPound;
      return '${lbs.toStringAsFixed(decimals)} lb';
    }
    final kg = grams / 1000.0;
    return '${kg.toStringAsFixed(decimals)}kg';
  }

  /// アイテム単体重量（g / oz 優先）を整形する。
  String formatItemWeight(int grams) {
    if (weightUnit == WeightUnit.imperial) {
      if (grams >= 454) {
        return '${(grams / _gramsPerPound).toStringAsFixed(1)}lb';
      }
      return '${(grams / _gramsPerOunce).toStringAsFixed(1)}oz';
    }
    final formatted = _formatWithCommas(grams);
    return '${formatted}g';
  }

  /// 重量上限などを簡潔に整形する。
  String formatLimit(int grams, {AppL10n? l10n}) {
    if (grams <= 0) return l10n?.noLimit ?? '制限なし';
    if (weightUnit == WeightUnit.imperial) {
      return '${(grams / _gramsPerPound).toStringAsFixed(1)}lb';
    }
    final kg = grams / 1000.0;
    final fixed = grams % 1000 == 0
        ? kg.toStringAsFixed(1)
        : kg.toStringAsFixed(grams % 100 == 0 ? 1 : 2);
    return '${fixed}kg';
  }

  /// 既定の重量制限ラベルを返す。
  String formatDefaultLimitLabel({AppL10n? l10n}) {
    if (l10n != null && l10n.isEnglish) {
      switch (defaultWeightLimitGrams) {
        case 0:
          return l10n.noLimit;
        case 7000:
          return '7 kg / 15.4 lb (LCC)';
        case 10000:
          return '10 kg / 22 lb (Carry-on)';
        case 20000:
          return '20 kg / 44 lb (Checked)';
        default:
          return formatLimit(defaultWeightLimitGrams, l10n: l10n);
      }
    }
    switch (defaultWeightLimitGrams) {
      case 0:
        return '制限なし';
      case 7000:
        return 'LCC機内 ${formatLimit(7000)}';
      case 10000:
        return '一般機内 ${formatLimit(10000)}';
      case 20000:
        return '預け入れ ${formatLimit(20000)}';
      default:
        return formatLimit(defaultWeightLimitGrams);
    }
  }

  /// 搭乗券カードなどに表示する重量制限タグを返す。
  String formatLimitTagLabel(int grams, AppL10n l10n) {
    if (l10n.isEnglish) {
      switch (grams) {
        case 0:
          return l10n.noLimit;
        case 7000:
          return '7 kg / 15.4 lb (LCC Carry-on)';
        case 10000:
          return '10 kg / 22 lb (Carry-on)';
        case 20000:
          return '20 kg / 44 lb (Checked Bag)';
        default:
          return formatLimit(grams, l10n: l10n);
      }
    }
    switch (grams) {
      case 0:
        return '制限なし';
      case 7000:
        return 'LCC機内 ${formatLimit(7000)}';
      case 10000:
        return '一般機内 ${formatLimit(10000)}';
      case 20000:
        return '預け入れ ${formatLimit(20000)}';
      default:
        return formatLimit(grams);
    }
  }

  static String _formatWithCommas(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}
