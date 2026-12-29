import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/presets.dart';
import '../models/packing_item.dart';
import '../models/packing_template.dart';

/// マイテンプレートの Hive 永続化サービス。
class TemplateService {
  static const String _boxName = 'packing_templates';
  static const String _metaBoxName = 'packing_templates_meta';
  static const String _kSeededKey = 'starter_templates_seeded';

  Future<void> init() async {
    try {
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(PackingItemAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(PackingTemplateAdapter());
      }

      if (!Hive.isBoxOpen(_boxName)) {
        await Hive.openBox<PackingTemplate>(_boxName);
      }
      if (!Hive.isBoxOpen(_metaBoxName)) {
        await Hive.openBox<dynamic>(_metaBoxName);
      }

      final metaBox = Hive.box<dynamic>(_metaBoxName);
      final seeded = metaBox.get(_kSeededKey, defaultValue: false) as bool;
      final box = Hive.box<PackingTemplate>(_boxName);
      if (!seeded && box.isEmpty) {
        for (final tpl in buildStarterTemplates()) {
          await box.put(tpl.id, tpl);
        }
        await metaBox.put(_kSeededKey, true);
      }
    } catch (e) {
      debugPrint('TemplateService 初期化エラー: $e');
      rethrow;
    }
  }

  List<PackingTemplate> getAllTemplates() {
    try {
      final box = Hive.box<PackingTemplate>(_boxName);
      return box.values.toList();
    } catch (e) {
      debugPrint('テンプレート取得エラー: $e');
      return [];
    }
  }

  Future<void> saveTemplate(PackingTemplate template) async {
    final box = Hive.box<PackingTemplate>(_boxName);
    await box.put(template.id, template);
  }

  Future<void> deleteTemplate(String id) async {
    final box = Hive.box<PackingTemplate>(_boxName);
    await box.delete(id);
  }

  Future<void> resetTemplates() async {
    final box = Hive.box<PackingTemplate>(_boxName);
    await box.clear();
    for (final tpl in buildStarterTemplates()) {
      await box.put(tpl.id, tpl);
    }
    final metaBox = Hive.box<dynamic>(_metaBoxName);
    await metaBox.put(_kSeededKey, true);
  }
}
