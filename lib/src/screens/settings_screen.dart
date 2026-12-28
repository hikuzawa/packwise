import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/template_provider.dart';
import '../providers/trip_provider.dart';
import '../services/csv_service.dart';
import '../theme/app_theme.dart';
import '../widgets/pro_upgrade_card.dart';
import '../widgets/weight_limit_sheet.dart';

/// 設定画面（独立版・CSVバックアップ版 / 画面6準拠）。
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer3<SettingsProvider, TripProvider, TemplateProvider>(
          builder: (context, settingsProvider, tripProvider, templateProvider, _) {
            final settings = settingsProvider.settings;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                // ブランド＋オフラインバッジ
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.oceanBlueSoft,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.luggage_outlined,
                        size: 18,
                        color: AppColors.oceanBlue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'PackWise',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.oceanBlue,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 3.5,
                            backgroundColor: AppColors.travelMint,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'オフライン動作',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  '設定',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ProUpgradeCard(
                  isPro: settings.isPro,
                  onUpgradeTap: () => _showProSheet(context, settingsProvider),
                  onRestoreTap: () => _handleRestore(context),
                ),
                const SizedBox(height: 22),
                const _SectionHeading('表示・パッキング設定'),
                const SizedBox(height: 8),
                _GroupedCard(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '重量の表示単位',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          _UnitToggle(
                            unit: settings.weightUnit,
                            onChanged: settingsProvider.setWeightUnit,
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: '既定の重量制限',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            settings.formatDefaultLimitLabel(),
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                      onTap: () => _editDefaultLimit(context, settingsProvider),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'チェック時の振動（ハプティクス）',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Switch(
                            value: settings.hapticsEnabled,
                            onChanged: settingsProvider.setHapticsEnabled,
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '予約・ギアPR表示',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: settings.isPro
                                  ? AppColors.travelMintSoft
                                  : AppColors.subtleSurface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              settings.isPro ? 'OFF（Pro有効）' : 'ON（Proで非表示）',
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: settings.isPro
                                    ? AppColors.travelMint
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const _SectionHeading('データ・オフライン管理'),
                const SizedBox(height: 8),
                _GroupedCard(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'データ保存方式',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.travelMintSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 13,
                                  color: AppColors.travelMint,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  '完全オフライン（端末内）',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.travelMint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '保存済みデータ',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '旅行 ${tripProvider.trips.length}件 ・ テンプレート ${templateProvider.templates.length}件',
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: 'CSVバックアップ書き出し',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!settings.isPro) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.oceanBlueSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Pro',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.oceanBlue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                      onTap: () => _exportCsv(
                        context,
                        tripProvider,
                        settings.isPro,
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: 'すべてのデータを初期化',
                      labelColor: AppColors.coralRed,
                      trailing: const Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: AppColors.coralRed,
                      ),
                      onTap: () => _confirmResetAll(
                        context,
                        tripProvider,
                        templateProvider,
                        settingsProvider,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const _SectionHeading('アプリ情報・サポート'),
                const SizedBox(height: 8),
                _GroupedCard(
                  children: [
                    _SettingsTile(
                      label: 'App Storeでレビューを書く',
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('ストア公開後にレビュー画面を開けます'),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: 'PR・アフィリエイト表記について',
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () => _showDisclosureSheet(
                        context,
                        title: 'PR・アフィリエイト表記について',
                        body:
                            'PackWise では、アプリ内の「旅サポート」「おすすめギア」カードに外部サービス（じゃらん・Amazon 等）へのアフィリエイトリンクを含む場合があります。\n\n'
                            '・対象カードにはすべて「PR」バッジを明記しています。\n'
                            '・PackWise Pro（買い切り）をご購入いただくと、これらの PR カードはすべて非表示になります。\n'
                            '・オフライン時は外部リンク先へアクセスしません。',
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: 'プライバシーポリシー・利用規約',
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () => _showDisclosureSheet(
                        context,
                        title: 'プライバシーポリシー・利用規約',
                        body:
                            'PackWise は旅行データ・持ち物リスト・テンプレート・設定をすべて端末内のローカルデータベース（Hive）にのみ保存します。\n\n'
                            'アカウント登録や外部サーバーへの持ち物データ送信は一切行いません。CSVバックアップ書き出しはユーザーご自身の操作で共有シート経由でのみ実行されます。',
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'バージョン',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'v1.0.0',
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editDefaultLimit(
    BuildContext context,
    SettingsProvider provider,
  ) async {
    final updated = await showWeightLimitSheet(
      context,
      initialGrams: provider.defaultWeightLimitGrams,
      title: '既定の重量制限',
    );
    if (updated != null) {
      await provider.setDefaultWeightLimit(updated);
    }
  }

  Future<void> _exportCsv(
    BuildContext context,
    TripProvider tripProvider,
    bool isPro,
  ) async {
    if (!isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSVバックアップ書き出しは PackWise Pro（買い切り ¥480）で利用できます'),
        ),
      );
      return;
    }
    try {
      await CsvService.exportAndShareCsv(tripProvider.trips);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSVバックアップの書き出しに失敗しました')),
        );
      }
    }
  }

  void _showProSheet(BuildContext context, SettingsProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'PackWise Pro（買い切り ¥480）',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'サブスクなしの買い切りプランです。App Store の課金設定完了後に本番購入が有効になります。\n'
                '（プレビュー確認用として、下のボタンからPro状態を切り替えることもできます）',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  provider.setProStatus(true);
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Proモード（プレビュー）を有効化しました。PRカードを非表示にしました'),
                    ),
                  );
                },
                child: const Text('Proを有効化（プレビュー）'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleRestore(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App Store の購入復元はリリースビルドで有効になります'),
      ),
    );
  }

  void _confirmResetAll(
    BuildContext context,
    TripProvider tripProvider,
    TemplateProvider templateProvider,
    SettingsProvider settingsProvider,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('すべてのデータを初期化'),
        content: const Text(
          '登録済みの旅行データ・カスタムテンプレート・設定を初期状態に戻します。よろしいですか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'キャンセル',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              await tripProvider.clearAllTrips();
              await templateProvider.resetTemplates();
              await settingsProvider.resetSettings();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('データを初期化しました')),
                );
              }
            },
            child: const Text(
              '初期化する',
              style: TextStyle(color: AppColors.coralRed),
            ),
          ),
        ],
      ),
    );
  }

  void _showDisclosureSheet(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('閉じる'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String text;

  const _SectionHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  final List<Widget> children;

  const _GroupedCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String label;
  final Color labelColor;
  final Widget trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.label,
    this.labelColor = AppColors.textPrimary,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: labelColor,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _UnitToggle extends StatelessWidget {
  final WeightUnit unit;
  final ValueChanged<WeightUnit> onChanged;

  const _UnitToggle({
    required this.unit,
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
        mainAxisSize: MainAxisSize.min,
        children: [
          _UnitPill(
            label: 'g / kg',
            selected: unit == WeightUnit.metric,
            onTap: () => onChanged(WeightUnit.metric),
          ),
          _UnitPill(
            label: 'lb / oz',
            selected: unit == WeightUnit.imperial,
            onTap: () => onChanged(WeightUnit.imperial),
          ),
        ],
      ),
    );
  }
}

class _UnitPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UnitPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.oceanBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
