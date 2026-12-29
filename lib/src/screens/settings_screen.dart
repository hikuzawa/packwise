import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';

import '../l10n/app_l10n.dart';
import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/template_provider.dart';
import '../providers/trip_provider.dart';
import '../services/csv_service.dart';
import '../services/pro_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pro_upgrade_card.dart';
import '../widgets/weight_limit_sheet.dart';

/// 設定画面（独立版・CSVバックアップ・StoreKit IAP 連携）。
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final pro = context.watch<ProController>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer3<SettingsProvider, TripProvider, TemplateProvider>(
          builder:
              (context, settingsProvider, tripProvider, templateProvider, _) {
            final settings = settingsProvider.settings;
            final isPro = pro.isPro;
            final priceLabel = pro.localizedPriceLabel(l10n);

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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircleAvatar(
                            radius: 3.5,
                            backgroundColor: AppColors.travelMint,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.worksOffline,
                            style: const TextStyle(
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
                Text(
                  l10n.tabSettings,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ProUpgradeCard(
                  isPro: isPro,
                  priceLabel: priceLabel,
                  isBusy: pro.isBusy,
                  statusMessage: pro.localizedStatusMessage(l10n),
                  onUpgradeTap: pro.buyPro,
                  onRestoreTap: pro.restorePurchases,
                ),
                const SizedBox(height: 22),
                _SectionHeading(l10n.displayAndPackingSection),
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
                          Expanded(
                            child: Text(
                              l10n.languageSettingLabel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          _LanguageToggle(
                            language: settings.appLanguage,
                            onChanged: settingsProvider.setAppLanguage,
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
                          Expanded(
                            child: Text(
                              l10n.weightUnitLabel,
                              style: const TextStyle(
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
                      label: l10n.defaultWeightLimitLabel,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 165),
                            child: Text(
                              settings.formatDefaultLimitLabel(l10n: l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tabularStyle(
                                const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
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
                          Expanded(
                            child: Text(
                              l10n.hapticsLabel,
                              style: const TextStyle(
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
                          Expanded(
                            child: Text(
                              l10n.prDisplayLabel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isPro
                                  ? AppColors.travelMintSoft
                                  : AppColors.subtleSurface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.prDisplayStatus(isPro),
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isPro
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
                _SectionHeading(l10n.dataAndOfflineSection),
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
                          Expanded(
                            child: Text(
                              l10n.storageModeLabel,
                              style: const TextStyle(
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_user_outlined,
                                  size: 13,
                                  color: AppColors.travelMint,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.storageOfflineBadge,
                                  style: const TextStyle(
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
                          Expanded(
                            child: Text(
                              l10n.savedDataLabel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            l10n.savedDataSummary(
                              tripProvider.trips.length,
                              templateProvider.templates.length,
                            ),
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
                      label: l10n.exportCsvBackupLabel,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isPro) ...[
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
                        isPro,
                        priceLabel,
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: l10n.resetAllDataLabel,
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
                        isPro,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _SectionHeading(l10n.aboutAndSupportSection),
                const SizedBox(height: 8),
                _GroupedCard(
                  children: [
                    _SettingsTile(
                      label: l10n.writeReviewLabel,
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () => _requestReview(context),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: l10n.prDisclosureLabel,
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () => _showDisclosureSheet(
                        context,
                        title: l10n.prDisclosureLabel,
                        body: l10n.prDisclosureBody,
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      label: l10n.privacyPolicyLabel,
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () => _showDisclosureSheet(
                        context,
                        title: l10n.privacyPolicyLabel,
                        body: l10n.privacyPolicyBody,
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
                          Text(
                            l10n.versionLabel,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'v1.1.0',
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
    final l10n = AppL10n.of(context);
    final updated = await showWeightLimitSheet(
      context,
      initialGrams: provider.defaultWeightLimitGrams,
      title: l10n.defaultWeightLimitLabel,
    );
    if (updated != null) {
      await provider.setDefaultWeightLimit(updated);
    }
  }

  Future<void> _exportCsv(
    BuildContext context,
    TripProvider tripProvider,
    bool isPro,
    String priceLabel,
  ) async {
    final l10n = AppL10n.of(context);
    if (!isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.csvBackupProRequiredMessage(priceLabel)),
        ),
      );
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    try {
      await CsvService.exportAndShareCsv(
        tripProvider.trips,
        l10n: l10n,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.csvBackupFailed)),
        );
      }
    }
  }

  Future<void> _requestReview(BuildContext context) async {
    final l10n = AppL10n.of(context);
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await review.requestReview();
        return;
      }
    } catch (_) {
      // シミュレータ・ストア未公開環境ではフォールバック表示
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reviewAfterReleaseMessage)),
      );
    }
  }

  void _confirmResetAll(
    BuildContext context,
    TripProvider tripProvider,
    TemplateProvider templateProvider,
    SettingsProvider settingsProvider,
    bool keepPro,
  ) {
    final l10n = AppL10n.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.resetAllDataLabel),
        content: Text(l10n.resetAllDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              await tripProvider.clearAllTrips();
              await templateProvider.resetTemplates();
              await settingsProvider.resetSettings();
              if (keepPro) {
                await settingsProvider.setProStatus(true);
              }
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.dataResetDoneMessage)),
                );
              }
            },
            child: Text(
              l10n.resetAllConfirmButton,
              style: const TextStyle(color: AppColors.coralRed),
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
    final l10n = AppL10n.of(context);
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
              child: Text(l10n.close),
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

class _LanguageToggle extends StatelessWidget {
  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;

  const _LanguageToggle({
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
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
            label: l10n.languageAuto,
            selected: language == AppLanguage.system,
            onTap: () => onChanged(AppLanguage.system),
          ),
          _UnitPill(
            label: l10n.languageJa,
            selected: language == AppLanguage.ja,
            onTap: () => onChanged(AppLanguage.ja),
          ),
          _UnitPill(
            label: l10n.languageEn,
            selected: language == AppLanguage.en,
            onTap: () => onChanged(AppLanguage.en),
          ),
        ],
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
