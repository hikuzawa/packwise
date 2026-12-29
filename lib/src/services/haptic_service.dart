import 'package:flutter/services.dart';

/// ユーザー設定に応じた触覚フィードバックヘルパー。
abstract final class HapticService {
  static Future<void> selection(bool enabled) async {
    if (!enabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // テスト環境や非対応端末では無視する
    }
  }

  static Future<void> lightImpact(bool enabled) async {
    if (!enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {
      // テスト環境や非対応端末では無視する
    }
  }
}
