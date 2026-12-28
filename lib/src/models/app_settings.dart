/// 重量表示の単位設定。
enum WeightUnit { metric, imperial }

/// アプリ設定（Hive の軽量ボックスへ保存）。
class AppSettings {
  static const double _gramsPerPound = 453.59237;
  static const double _gramsPerOunce = 28.349523125;

  final WeightUnit weightUnit;
  final int defaultWeightLimitGrams;
  final bool hapticsEnabled;
  final bool isPro;

  const AppSettings({
    this.weightUnit = WeightUnit.metric,
    this.defaultWeightLimitGrams = 7000,
    this.hapticsEnabled = true,
    this.isPro = false,
  });

  AppSettings copyWith({
    WeightUnit? weightUnit,
    int? defaultWeightLimitGrams,
    bool? hapticsEnabled,
    bool? isPro,
  }) {
    return AppSettings(
      weightUnit: weightUnit ?? this.weightUnit,
      defaultWeightLimitGrams:
          defaultWeightLimitGrams ?? this.defaultWeightLimitGrams,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      isPro: isPro ?? this.isPro,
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
  String formatLimit(int grams) {
    if (grams <= 0) return '制限なし';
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
  String formatDefaultLimitLabel() {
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
