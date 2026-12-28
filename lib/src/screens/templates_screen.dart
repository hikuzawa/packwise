import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../models/packing_item.dart';
import '../models/packing_template.dart';
import '../providers/settings_provider.dart';
import '../providers/template_provider.dart';
import '../providers/trip_provider.dart';
import '../services/pro_controller.dart';
import '../theme/app_theme.dart';
import 'trip_detail_screen.dart';

/// マイテンプレート管理タブ画面（画面5のテンプレート部分を独立化）。
class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer3<TemplateProvider, TripProvider, SettingsProvider>(
          builder: (context, templateProvider, tripProvider, settingsProvider, _) {
            final templates = templateProvider.templates;
            final settings = settingsProvider.settings;
            final isPro = context.watch<ProController>().isPro;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'テンプレート',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _openCreateTemplateSheet(
                        context,
                        templateProvider,
                        isPro,
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('テンプレート作成'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text(
                      'マイテンプレート',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      isPro
                          ? '${templates.length}件（無制限）'
                          : '${templates.length} / ${TemplateProvider.freeLimit}件',
                      style: tabularStyle(
                        const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (templates.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Center(
                      child: Text(
                        'テンプレートがまだありません',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < templates.length; i++) ...[
                    _TemplateTagCard(
                      template: templates[i],
                      settings: settings,
                      accentColor: _accentForIndex(i, templates[i]),
                      onUse: () => _useTemplate(
                        context,
                        templates[i],
                        tripProvider,
                      ),
                      onDelete: templates[i].isBuiltIn
                          ? null
                          : () => _confirmDelete(
                                context,
                                templateProvider,
                                templates[i],
                              ),
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.oceanBlueSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.tips_and_updates_outlined,
                        color: AppColors.oceanBlue,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '旅行カードの「…」や詳細画面メニューからも、今の持ち物リストをテンプレート保存できます。',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.oceanBlueDeep,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Color _accentForIndex(int index, PackingTemplate tpl) {
    if (tpl.weightLimitGrams > 0 && tpl.totalWeightGrams <= tpl.weightLimitGrams) {
      return AppColors.travelMint;
    }
    if (index % 3 == 0) return AppColors.oceanBlue;
    if (index % 3 == 1) return AppColors.travelMint;
    return AppColors.textSecondary;
  }

  Future<void> _useTemplate(
    BuildContext context,
    PackingTemplate template,
    TripProvider tripProvider,
  ) async {
    final result = await showModalBottomSheet<({String name, DateTime date})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _UseTemplateSheet(templateName: template.name),
    );
    if (result == null) return;
    final created = await tripProvider.createTripFromTemplate(
      template,
      name: result.name,
      departureDate: result.date,
    );
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: created.id)),
    );
  }

  Future<void> _openCreateTemplateSheet(
    BuildContext context,
    TemplateProvider templateProvider,
    bool isPro,
  ) async {
    if (!templateProvider.canAddMore(isPro)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('無料プランはテンプレート3件までです。設定タブのProで無制限保存できます'),
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<({String name, String tag})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CreateTemplateSheet(),
    );
    if (result == null) return;

    final ts = DateTime.now().microsecondsSinceEpoch;
    await templateProvider.addTemplate(
      PackingTemplate(
        id: 'tpl_$ts',
        name: result.name,
        tag: result.tag,
        durationDays: 2,
        purpose: '観光',
        climate: '暖かい',
        weightLimitGrams: 7000,
        isBuiltIn: false,
        items: [
          PackingItem(
            id: 'ti_${ts}_1',
            name: '財布（現金・カード）',
            category: '必須',
            weightGrams: 150,
            count: 1,
          ),
          PackingItem(
            id: 'ti_${ts}_2',
            name: 'スマートフォン',
            category: 'ガジェット',
            weightGrams: 200,
            count: 1,
          ),
          PackingItem(
            id: 'ti_${ts}_3',
            name: '充電器・ケーブル',
            category: 'ガジェット',
            weightGrams: 150,
            count: 1,
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    TemplateProvider provider,
    PackingTemplate template,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('テンプレート削除'),
        content: Text('「${template.name}」を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'キャンセル',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTemplate(template.id);
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              '削除',
              style: TextStyle(color: AppColors.coralRed),
            ),
          ),
        ],
      ),
    );
  }
}

class _UseTemplateSheet extends StatefulWidget {
  final String templateName;

  const _UseTemplateSheet({required this.templateName});

  @override
  State<_UseTemplateSheet> createState() => _UseTemplateSheetState();
}

class _UseTemplateSheetState extends State<_UseTemplateSheet> {
  late final TextEditingController _nameController;
  DateTime _departureDate = DateTime.now().add(const Duration(days: 7));

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.templateName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final dateFormat = DateFormat('yyyy/MM/dd', 'ja_JP');

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '「${widget.templateName}」から作成',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '旅行名',
              fillColor: AppColors.warmSand,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _departureDate,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 730)),
              );
              if (picked != null && mounted) {
                setState(() => _departureDate = picked);
              }
            },
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.warmSand,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Text(
                    '出発日: ${dateFormat.format(_departureDate)}',
                    style: tabularStyle(
                      const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.oceanBlue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final name = _nameController.text.trim().isEmpty
                  ? widget.templateName
                  : _nameController.text.trim();
              Navigator.of(context).pop((name: name, date: _departureDate));
            },
            child: const Text('このテンプレートで作成'),
          ),
        ],
      ),
    );
  }
}

class _CreateTemplateSheet extends StatefulWidget {
  const _CreateTemplateSheet();

  @override
  State<_CreateTemplateSheet> createState() => _CreateTemplateSheetState();
}

class _CreateTemplateSheetState extends State<_CreateTemplateSheet> {
  final _nameController = TextEditingController();
  final _tagController = TextEditingController(text: 'カスタム');

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '新しいテンプレートを作成',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'テンプレート名',
              hintText: '例: 温泉1泊セット',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tagController,
            decoration: const InputDecoration(
              labelText: 'タグ',
              hintText: '例: 温泉・週末',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final name = _nameController.text.trim();
              if (name.isEmpty) return;
              final tag = _tagController.text.trim().isEmpty
                  ? 'カスタム'
                  : _tagController.text.trim();
              Navigator.of(context).pop((name: name, tag: tag));
            },
            child: const Text('テンプレートを作成'),
          ),
        ],
      ),
    );
  }
}

class _TemplateTagCard extends StatelessWidget {
  final PackingTemplate template;
  final AppSettings settings;
  final Color accentColor;
  final VoidCallback onUse;
  final VoidCallback? onDelete;

  const _TemplateTagCard({
    required this.template,
    required this.settings,
    required this.accentColor,
    required this.onUse,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final withinLimit = template.weightLimitGrams > 0 &&
        template.totalWeightGrams <= template.weightLimitGrams;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: accentColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            template.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.subtleSurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            template.tag,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${template.totalItemCount}アイテム ・ '
                          '${settings.formatWeight(template.totalWeightGrams, decimals: 1)}',
                          style: tabularStyle(
                            const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (withinLimit)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.travelMintSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${settings.formatLimit(template.weightLimitGrams)}以内',
                              style: tabularStyle(
                                const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.travelMint,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      iconSize: 19,
                      color: AppColors.textSecondary,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  TextButton(
                    onPressed: onUse,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.oceanBlueSoft,
                      foregroundColor: AppColors.oceanBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('使う'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
