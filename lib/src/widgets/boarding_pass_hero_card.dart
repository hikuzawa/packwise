import 'package:flutter/material.dart';

import '../l10n/app_l10n.dart';
import '../models/app_settings.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../theme/app_theme.dart';
import 'weight_gauge_bar.dart';

/// ホーム画面最上部の「次の出発」搭乗券風ヒーローカード。
class BoardingPassHeroCard extends StatelessWidget {
  final Trip trip;
  final AppSettings settings;
  final VoidCallback onTap;

  const BoardingPassHeroCard({
    super.key,
    required this.trip,
    required this.settings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final totalWeight = trip.totalWeightGrams;
    final isOverWeight = trip.isOverWeight;
    final isUnlimited = trip.weightLimitGrams <= 0;
    final weightStatusText = isUnlimited
        ? l10n.noLimitSet
        : isOverWeight
            ? l10n.weightOverShort(
                settings.formatWeight(
                  (totalWeight - trip.weightLimitGrams).abs(),
                  decimals: 1,
                ),
              )
            : l10n.weightRemainingShort(
                settings.formatWeight(trip.weightDeltaGrams, decimals: 1),
              );

    final limitTagLabel =
        settings.formatLimitTagLabel(trip.weightLimitGrams, l10n);
    final separator = l10n.isJapanese ? ' ・ ' : ' · ';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 搭乗券風の上部オーシャンブルー帯
              Container(height: 6, color: AppColors.oceanBlue),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            trip.name,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.oceanBlueSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            trip.localizedCountdownLabel(l10n),
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.oceanBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.formatFullDate(trip.departureDate)}$separator${l10n.durationDaysLabel(trip.durationDays)}',
                      style: tabularStyle(
                        const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MiniChip(label: l10n.purposeLabel(trip.purpose)),
                        _MiniChip(label: l10n.climateLabel(trip.climate)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardWhite,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Text(
                            limitTagLabel,
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // ミシン目セパレーター（左右半円ノッチ付き）
              const _PerforationDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.packingProgressLabel(
                              trip.progressPercent,
                              trip.packedItemCount,
                              trip.totalItemCount,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.oceanBlue,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.itemsRemainingLabel(
                            trip.totalItemCount - trip.packedItemCount,
                          ),
                          style: tabularStyle(
                            const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: trip.progress,
                        minHeight: 8,
                        backgroundColor: AppColors.subtleSurface,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          trip.progressPercent == 100 && trip.totalItemCount > 0
                              ? AppColors.travelMint
                              : AppColors.oceanBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.bagWeightLabel} ${settings.formatWeight(totalWeight, decimals: 1)}'
                            '${isUnlimited ? '' : ' / ${settings.formatLimit(trip.weightLimitGrams, l10n: l10n)}'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tabularStyle(
                              TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isOverWeight
                                    ? AppColors.coralRed
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          weightStatusText,
                          style: tabularStyle(
                            TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isOverWeight
                                  ? AppColors.coralRed
                                  : isUnlimited
                                      ? AppColors.textSecondary
                                      : AppColors.travelMint,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    WeightGaugeBar(
                      currentGrams: totalWeight,
                      limitGrams: trip.weightLimitGrams,
                      height: 8,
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

class _MiniChip extends StatelessWidget {
  final String label;

  const _MiniChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.subtleSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _PerforationDivider extends StatelessWidget {
  const _PerforationDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: CustomPaint(
              size: const Size(double.infinity, 1),
              painter: _DashedLinePainter(),
            ),
          ),
          Positioned(
            left: -9,
            child: _notchCircle(),
          ),
          Positioned(
            right: -9,
            child: _notchCircle(),
          ),
        ],
      ),
    );
  }

  Widget _notchCircle() {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.warmSand,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cardBorder),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cardBorder
      ..strokeWidth = 1.5;

    const dashWidth = 6.0;
    const gapWidth = 5.0;
    var x = 0.0;
    while (x < size.width) {
      final endX = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0), Offset(endX, 0), paint);
      x += dashWidth + gapWidth;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
