import 'package:flutter/foundation.dart';

import '../models/packing_template.dart';
import '../models/trip.dart';
import '../services/template_service.dart';

/// マイテンプレートの状態管理を行う Provider。
class TemplateProvider extends ChangeNotifier {
  static const int freeLimit = 3;

  final TemplateService _templateService;
  List<PackingTemplate> _templates = [];

  TemplateProvider(this._templateService);

  List<PackingTemplate> get templates => _templates;

  void loadTemplates() {
    _templates = _templateService.getAllTemplates();
    notifyListeners();
  }

  bool canAddMore(bool isPro) => isPro || _templates.length < freeLimit;

  Future<void> addTemplate(PackingTemplate template) async {
    _templates.add(template);
    notifyListeners();
    await _templateService.saveTemplate(template);
  }

  Future<PackingTemplate> saveTripAsTemplate(
    Trip trip, {
    String? name,
    String? tag,
  }) async {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final clonedItems = [
      for (var i = 0; i < trip.items.length; i++)
        trip.items[i].copyWith(id: 'tplitem_${ts}_$i', isPacked: false),
    ];

    final template = PackingTemplate(
      id: 'tpl_$ts',
      name: (name == null || name.trim().isEmpty) ? trip.name : name.trim(),
      tag: (tag == null || tag.trim().isEmpty) ? trip.purpose : tag.trim(),
      durationDays: trip.durationDays,
      purpose: trip.purpose,
      climate: trip.climate,
      weightLimitGrams: trip.weightLimitGrams,
      items: clonedItems,
      isBuiltIn: false,
    );

    await addTemplate(template);
    return template;
  }

  Future<void> deleteTemplate(String id) async {
    _templates.removeWhere((t) => t.id == id);
    notifyListeners();
    await _templateService.deleteTemplate(id);
  }

  Future<void> resetTemplates() async {
    await _templateService.resetTemplates();
    _templates = _templateService.getAllTemplates();
    notifyListeners();
  }
}
