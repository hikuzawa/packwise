import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/presets.dart';
import '../models/app_settings.dart';
import '../models/packing_item.dart';
import '../models/trip.dart';
import '../providers/settings_provider.dart';
import '../providers/template_provider.dart';
import '../providers/trip_provider.dart';
import '../services/csv_service.dart';
import '../services/haptic_service.dart';
import '../services/pro_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_item_sheet.dart';
import '../widgets/affiliate_pr_cards.dart';
import '../widgets/progress_ring.dart';
import '../widgets/weight_gauge_bar.dart';
import '../widgets/weight_limit_sheet.dart';

/// パッキング詳細画面（画面2 & 画面8準拠）。
class TripDetailScreen extends StatefulWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  bool _unpackedOnly = false;
  String _selectedCategory = 'すべて';
  bool _gearPrDismissed = false;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('M/d', 'ja_JP');

    return Consumer3<TripProvider, SettingsProvider, TemplateProvider>(
      builder: (context, tripProvider, settingsProvider, templateProvider, _) {
        final idx = tripProvider.trips.indexWhere((t) => t.id == widget.tripId);
        if (idx == -1) {
          return Scaffold(
            appBar: AppBar(title: const Text('パッキングリスト')),
            body: const Center(
              child: Text(
                '該当する旅行データが見つかりません',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        final trip = tripProvider.trips[idx];
        final settings = settingsProvider.settings;
        final isPro = context.watch<ProController>().isPro;
        final isOverWeight = trip.isOverWeight;
        final totalWeight = trip.totalWeightGrams;
        final showGearPr = !isPro && !_gearPrDismissed && isOverWeight;

        // フィルタリング後のカテゴリ分類
        final categorized = <String, List<PackingItem>>{
          for (final c in kPackingCategories) c: [],
        };
        for (final item in trip.items) {
          if (_unpackedOnly && item.isPacked) continue;
          final cat = kPackingCategories.contains(item.category)
              ? item.category
              : 'その他';
          if (_selectedCategory != 'すべて' && cat != _selectedCategory) continue;
          categorized[cat]!.add(item);
        }

        // カテゴリ統計（全体基準）
        final categoryStats = <String, ({int packed, int total, int weight})>{};
        for (final c in kPackingCategories) {
          categoryStats[c] = (packed: 0, total: 0, weight: 0);
        }
        for (final item in trip.items) {
          final cat = kPackingCategories.contains(item.category)
              ? item.category
              : 'その他';
          final prev = categoryStats[cat]!;
          categoryStats[cat] = (
            packed: prev.packed + (item.isPacked ? 1 : 0),
            total: prev.total + 1,
            weight: prev.weight + (item.weightGrams * item.count),
          );
        }

        final visibleCategories = kPackingCategories
            .where((c) => categorized[c]!.isNotEmpty)
            .toList();

        return Scaffold(
          appBar: AppBar(
            leadingWidth: 74,
            leading: TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.chevron_left, size: 22),
              label: const Text('旅行'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.only(left: 4),
              ),
            ),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trip.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${dateFormat.format(trip.departureDate)}出発 ・ ${trip.durationDays}日間 ・ ${trip.purpose} ・ ${trip.climate}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => _editWeightLimit(context, tripProvider, trip),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 36),
                ),
                child: const Text('制限変更', style: TextStyle(fontSize: 13)),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, size: 20),
                onSelected: (value) async {
                  if (value == 'template') {
                    await _saveAsTemplate(
                      context,
                      trip,
                      templateProvider,
                      isPro,
                    );
                  } else if (value == 'csv') {
                    await _exportSingleTripCsv(context, trip, isPro);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'template',
                    child: Text('テンプレートに保存'),
                  ),
                  PopupMenuItem(
                    value: 'csv',
                    child: Text('CSV書き出し'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              // 固定ダッシュボードヘッダー
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: _SummaryDashboardCard(
                  trip: trip,
                  settings: settings,
                  totalWeight: totalWeight,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    if (showGearPr) ...[
                      DetailGearPrCard(
                        trip: trip,
                        isOverWeight: isOverWeight,
                        onDismiss: () => setState(() => _gearPrDismissed = true),
                      ),
                      const SizedBox(height: 12),
                    ],
                    // 「すべて / 未完了のみ」切替トグル
                    _FilterSegmentedToggle(
                      unpackedOnly: _unpackedOnly,
                      onChanged: (value) => setState(() => _unpackedOnly = value),
                    ),
                    const SizedBox(height: 10),
                    // カテゴリチップ
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: kPackingCategories.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final label =
                              i == 0 ? 'すべて' : kPackingCategories[i - 1];
                          final selected = _selectedCategory == label;
                          return ChoiceChip(
                            label: Text(label),
                            selected: selected,
                            showCheckmark: false,
                            backgroundColor: AppColors.cardWhite,
                            selectedColor: AppColors.oceanBlue,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.oceanBlue
                                  : AppColors.cardBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedCategory = label),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (visibleCategories.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 30,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 36,
                              color: AppColors.travelMint,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _unpackedOnly
                                  ? '未完了のアイテムはありません'
                                  : '該当するアイテムがありません',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      for (final category in visibleCategories) ...[
                        _CategorySectionHeader(
                          category: category,
                          packed: categoryStats[category]!.packed,
                          total: categoryStats[category]!.total,
                          weightText: settings
                              .formatItemWeight(categoryStats[category]!.weight),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardWhite,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0;
                                  i < categorized[category]!.length;
                                  i++) ...[
                                if (i > 0) const Divider(height: 1),
                                _PackingItemRow(
                                  item: categorized[category]![i],
                                  settings: settings,
                                  onToggle: () {
                                    HapticService.selection(
                                      settings.hapticsEnabled,
                                    );
                                    tripProvider.toggleItemPacked(
                                      trip.id,
                                      categorized[category]![i].id,
                                    );
                                  },
                                  onDecrement: () {
                                    HapticService.selection(
                                      settings.hapticsEnabled,
                                    );
                                    tripProvider.updateItemCount(
                                      trip.id,
                                      categorized[category]![i].id,
                                      -1,
                                    );
                                  },
                                  onIncrement: () {
                                    HapticService.selection(
                                      settings.hapticsEnabled,
                                    );
                                    tripProvider.updateItemCount(
                                      trip.id,
                                      categorized[category]![i].id,
                                      1,
                                    );
                                  },
                                  onEdit: () => _openAddOrEditItem(
                                    context,
                                    tripProvider,
                                    trip,
                                    settings,
                                    existing: categorized[category]![i],
                                  ),
                                  onDelete: () {
                                    final removed = categorized[category]![i];
                                    tripProvider.deleteItem(trip.id, removed.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('「${removed.name}」を削除しました'),
                                        action: SnackBarAction(
                                          label: '戻す',
                                          textColor: Colors.white,
                                          onPressed: () {
                                            tripProvider.addItem(trip.id, removed);
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    if (!isPro) ...[
                      DetailJalanPrRow(trip: trip),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              // 下部固定 CTA
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: AppColors.warmSand,
                  border: Border(
                    top: BorderSide(color: AppColors.cardBorder, width: 1),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: ElevatedButton.icon(
                    onPressed: () => _openAddOrEditItem(
                      context,
                      tripProvider,
                      trip,
                      settings,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('アイテム追加'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openAddOrEditItem(
    BuildContext context,
    TripProvider tripProvider,
    Trip trip,
    AppSettings settings, {
    PackingItem? existing,
  }) async {
    final result = await showAddItemSheet(
      context,
      currentTotalGrams: trip.totalWeightGrams,
      weightLimitGrams: trip.weightLimitGrams,
      settings: settings,
      existingItem: existing,
    );
    if (result == null) return;
    if (existing != null) {
      await tripProvider.updateItem(trip.id, result);
    } else {
      await tripProvider.addItem(trip.id, result);
    }
  }

  Future<void> _editWeightLimit(
    BuildContext context,
    TripProvider tripProvider,
    Trip trip,
  ) async {
    final updated = await showWeightLimitSheet(
      context,
      initialGrams: trip.weightLimitGrams,
    );
    if (updated != null) {
      await tripProvider.updateWeightLimit(trip.id, updated);
    }
  }

  Future<void> _saveAsTemplate(
    BuildContext context,
    Trip trip,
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
    await templateProvider.saveTripAsTemplate(trip);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('「${trip.name}」をテンプレートに保存しました')),
      );
    }
  }

  Future<void> _exportSingleTripCsv(
    BuildContext context,
    Trip trip,
    bool isPro,
  ) async {
    if (!isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV書き出しは PackWise Pro（買い切り ¥480）で利用できます'),
        ),
      );
      return;
    }
    try {
      await CsvService.exportAndShareCsv([trip], filePrefix: 'packwise_trip');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV書き出しに失敗しました')),
        );
      }
    }
  }
}

class _SummaryDashboardCard extends StatelessWidget {
  final Trip trip;
  final AppSettings settings;
  final int totalWeight;

  const _SummaryDashboardCard({
    required this.trip,
    required this.settings,
    required this.totalWeight,
  });

  @override
  Widget build(BuildContext context) {
    final isOverWeight = trip.isOverWeight;
    final hasLimit = trip.weightLimitGrams > 0;
    final overGrams = (totalWeight - trip.weightLimitGrams).abs();
    final limitLabel =
        trip.weightLimitGrams == 7000 ? 'LCC上限' : '上限';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: trip.progress,
            packedCount: trip.packedItemCount,
            totalCount: trip.totalItemCount,
            size: 82,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '手荷物重量',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      settings.formatWeight(totalWeight, decimals: 2),
                      style: tabularStyle(
                        TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isOverWeight
                              ? AppColors.coralRed
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (hasLimit)
                      Text(
                        ' / ${settings.formatLimit(trip.weightLimitGrams)}',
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
                const SizedBox(height: 6),
                WeightGaugeBar(
                  currentGrams: totalWeight,
                  limitGrams: trip.weightLimitGrams,
                  height: 9,
                ),
                const SizedBox(height: 6),
                if (isOverWeight)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.coralRedSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '⚠️ $limitLabelを +${settings.formatWeight(overGrams, decimals: 2)} 超過中',
                      style: tabularStyle(
                        const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.coralRed,
                        ),
                      ),
                    ),
                  )
                else if (hasLimit)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.travelMintSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'あと ${settings.formatWeight(overGrams, decimals: 2)} 余裕あり',
                      style: tabularStyle(
                        const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.travelMint,
                        ),
                      ),
                    ),
                  )
                else
                  const Text(
                    '重量制限なし（自由入力で上限設定可）',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSegmentedToggle extends StatelessWidget {
  final bool unpackedOnly;
  final ValueChanged<bool> onChanged;

  const _FilterSegmentedToggle({
    required this.unpackedOnly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.subtleSurface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _SegmentButton(
            label: 'すべて',
            selected: !unpackedOnly,
            onTap: () => onChanged(false),
          ),
          _SegmentButton(
            label: '未完了のみ',
            selected: unpackedOnly,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.oceanBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySectionHeader extends StatelessWidget {
  final String category;
  final int packed;
  final int total;
  final String weightText;

  const _CategorySectionHeader({
    required this.category,
    required this.packed,
    required this.total,
    required this.weightText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        children: [
          Text(
            category,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          Text(
            '$packed/$total完了 ・ $weightText',
            style: tabularStyle(
              const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackingItemRow extends StatelessWidget {
  final PackingItem item;
  final AppSettings settings;
  final VoidCallback onToggle;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PackingItemRow({
    required this.item,
    required this.settings,
    required this.onToggle,
    required this.onDecrement,
    required this.onIncrement,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = item.weightGrams * item.count;
    final isVeryHeavy = item.weightGrams >= 1000;
    final isHeavy = item.weightGrams >= 500;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.coralRed,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // 44pt タップ領域の円形チェック
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onToggle,
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isPacked
                            ? AppColors.travelMint
                            : Colors.transparent,
                        border: Border.all(
                          color: item.isPacked
                              ? AppColors.travelMint
                              : AppColors.textSecondary.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: item.isPacked
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // 品名＋重量バッジをサブタイトル行へ逃がし、長い品名も省略せず表示
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        decoration: item.isPacked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: item.isPacked
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          item.count > 1
                              ? '${settings.formatItemWeight(item.weightGrams)} × ${item.count} = ${settings.formatItemWeight(subtotal)}'
                              : '${settings.formatItemWeight(item.weightGrams)} × 1',
                          style: tabularStyle(
                            const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (isHeavy)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: isVeryHeavy
                                  ? AppColors.coralRedSoft
                                  : AppColors.subtleSurface,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              settings.formatWeight(
                                item.weightGrams,
                                decimals: 1,
                              ),
                              style: tabularStyle(
                                TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isVeryHeavy
                                      ? AppColors.coralRed
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // 1タップ個数 ± ピルステッパー
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.subtleSurface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MiniStepButton(
                      icon: Icons.remove,
                      semanticLabel: '${item.name}を減らす',
                      onTap: item.count > 1 ? onDecrement : null,
                    ),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${item.count}',
                        textAlign: TextAlign.center,
                        style: tabularStyle(
                          const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    _MiniStepButton(
                      icon: Icons.add,
                      semanticLabel: '${item.name}を増やす',
                      onTap: item.count < 99 ? onIncrement : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStepButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  const _MiniStepButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 36,
          child: Icon(
            icon,
            size: 16,
            color: onTap != null
                ? AppColors.textPrimary
                : AppColors.textSecondary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
