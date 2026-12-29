import 'package:flutter/foundation.dart';

import '../l10n/app_l10n.dart';
import '../models/app_settings.dart';
import '../services/settings_service.dart';

/// アプリ設定の状態管理を行う Provider。
class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService;
  AppSettings _settings = const AppSettings();

  SettingsProvider(this._settingsService);

  AppSettings get settings => _settings;
  WeightUnit get weightUnit => _settings.weightUnit;
  int get defaultWeightLimitGrams => _settings.defaultWeightLimitGrams;
  bool get hapticsEnabled => _settings.hapticsEnabled;
  bool get isPro => _settings.isPro;
  AppLanguage get appLanguage => _settings.appLanguage;

  void loadSettings() {
    _settings = _settingsService.loadSettings();
    notifyListeners();
  }

  String formatWeight(int grams, {int decimals = 2}) =>
      _settings.formatWeight(grams, decimals: decimals);

  String formatItemWeight(int grams) => _settings.formatItemWeight(grams);

  String formatLimit(int grams, {AppL10n? l10n}) =>
      _settings.formatLimit(grams, l10n: l10n);

  String formatDefaultLimitLabel({AppL10n? l10n}) =>
      _settings.formatDefaultLimitLabel(l10n: l10n);

  Future<void> setWeightUnit(WeightUnit unit) async {
    if (_settings.weightUnit == unit) return;
    _settings = _settings.copyWith(weightUnit: unit);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  Future<void> setDefaultWeightLimit(int grams) async {
    if (_settings.defaultWeightLimitGrams == grams) return;
    _settings = _settings.copyWith(defaultWeightLimitGrams: grams);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    if (_settings.hapticsEnabled == enabled) return;
    _settings = _settings.copyWith(hapticsEnabled: enabled);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  Future<void> setAppLanguage(AppLanguage language) async {
    if (_settings.appLanguage == language) return;
    _settings = _settings.copyWith(appLanguage: language);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  Future<void> setProStatus(bool isPro) async {
    if (_settings.isPro == isPro) return;
    _settings = _settings.copyWith(isPro: isPro);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  Future<void> resetSettings() async {
    await _settingsService.resetSettings();
    _settings = const AppSettings();
    notifyListeners();
  }
}
