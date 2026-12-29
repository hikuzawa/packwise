import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/app_settings.dart';

/// アプリ設定の Hive 永続化サービス。
class SettingsService {
  static const String _boxName = 'app_settings';
  static const String _kWeightUnit = 'weight_unit';
  static const String _kDefaultLimit = 'default_weight_limit_grams';
  static const String _kHapticsEnabled = 'haptics_enabled';
  static const String _kIsPro = 'is_pro';
  static const String _kAppLanguage = 'app_language';

  Future<void> init() async {
    try {
      if (!Hive.isBoxOpen(_boxName)) {
        await Hive.openBox<dynamic>(_boxName);
      }
    } catch (e) {
      debugPrint('SettingsService 初期化エラー: $e');
      rethrow;
    }
  }

  AppSettings loadSettings() {
    try {
      final box = Hive.box<dynamic>(_boxName);
      final unitIndex = box.get(_kWeightUnit, defaultValue: 0) as int;
      final defaultLimit = box.get(_kDefaultLimit, defaultValue: 7000) as int;
      final haptics = box.get(_kHapticsEnabled, defaultValue: true) as bool;
      final isPro = box.get(_kIsPro, defaultValue: false) as bool;
      final langRaw = box.get(_kAppLanguage, defaultValue: 'system') as String;

      return AppSettings(
        weightUnit: unitIndex == 1 ? WeightUnit.imperial : WeightUnit.metric,
        defaultWeightLimitGrams: defaultLimit,
        hapticsEnabled: haptics,
        isPro: isPro,
        appLanguage: _parseLanguage(langRaw),
      );
    } catch (e) {
      debugPrint('設定読み込みエラー: $e');
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final box = Hive.box<dynamic>(_boxName);
    await box.put(
      _kWeightUnit,
      settings.weightUnit == WeightUnit.imperial ? 1 : 0,
    );
    await box.put(_kDefaultLimit, settings.defaultWeightLimitGrams);
    await box.put(_kHapticsEnabled, settings.hapticsEnabled);
    await box.put(_kIsPro, settings.isPro);
    await box.put(_kAppLanguage, settings.appLanguage.name);
  }

  Future<void> resetSettings() async {
    final box = Hive.box<dynamic>(_boxName);
    await box.clear();
  }

  static AppLanguage _parseLanguage(String raw) {
    switch (raw) {
      case 'ja':
        return AppLanguage.ja;
      case 'en':
        return AppLanguage.en;
      default:
        return AppLanguage.system;
    }
  }
}
