import 'package:flutter/material.dart';

import '../l10n/app_l10n.dart';
import '../models/trip.dart';
import '../services/affiliate_service.dart';
import '../theme/app_theme.dart';

/// 景品表示法（ステマ規制）対応の共通「PR」バッジ。
class PrBadge extends StatelessWidget {
  const PrBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.subtleSurface,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: const Text(
        'PR',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// ホーム画面「〇〇の旅サポート (PR)」横スクロールセクション（案A）。
class HomeTravelSupportSection extends StatelessWidget {
  final Trip? nextTrip;

  const HomeTravelSupportSection({
    super.key,
    required this.nextTrip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final cards = AffiliateService.buildHomePartnerCards(
      nextTrip,
      isEnglish: l10n.isEnglish,
    );
    final dest = nextTrip != null && nextTrip!.name.trim().isNotEmpty
        ? nextTrip!.name.trim().split(RegExp(r'\s+')).first
        : null;
    final heading = l10n.homeTravelSupportHeading(dest);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                heading,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const PrBadge(),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _HomePartnerCard(data: cards[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _HomePartnerCard extends StatelessWidget {
  final TravelPartnerCardData data;

  const _HomePartnerCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final accent = data.isJalan ? AppColors.jalanOrange : AppColors.amazonAmber;
    final soft =
        data.isJalan ? AppColors.jalanOrangeSoft : AppColors.amazonAmberSoft;

    return SizedBox(
      width: 266,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _handleTap(context, data.url),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: soft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                data.partnerLabel,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const PrBadge(),
                            const Spacer(),
                            Icon(data.icon, size: 18, color: accent),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.subtitle,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            data.ctaLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// パッキング詳細画面の文脈連動 Amazon ギア提案カード（閉じるボタン付き）。
class DetailGearPrCard extends StatelessWidget {
  final Trip trip;
  final bool isOverWeight;
  final VoidCallback onDismiss;

  const DetailGearPrCard({
    super.key,
    required this.trip,
    required this.isOverWeight,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final recommendations = AffiliateService.buildDetailGearRecommendations(
      trip,
      isOverWeight: isOverWeight,
      isEnglish: l10n.isEnglish,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.amazonAmber.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 16,
                color: AppColors.oceanBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.detailGearHeading(isOverWeight),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const PrBadge(),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.amazonAmberSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Amazon',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.amazonAmber,
                  ),
                ),
              ),
              SizedBox(
                width: 30,
                height: 30,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  tooltip: l10n.close,
                  onPressed: onDismiss,
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 122,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recommendations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = recommendations[index];
                return SizedBox(
                  width: 172,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warmSand,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.cardWhite,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Icon(
                                item.icon,
                                size: 17,
                                color: AppColors.oceanBlue,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.meta,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          height: 30,
                          child: TextButton(
                            onPressed: () => _handleTap(context, item.url),
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.amazonAmberSoft,
                              foregroundColor: AppColors.amazonAmber,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: Text(l10n.viewOnAmazon),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// パッキング詳細画面下部のコンパクトなじゃらん導線バー（日本語モードのみ表示）。
class DetailJalanPrRow extends StatelessWidget {
  final Trip trip;

  const DetailJalanPrRow({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    if (l10n.isEnglish) {
      return const SizedBox.shrink();
    }
    final data = AffiliateService.buildDetailJalanCard(trip);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _handleTap(context, data.url),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.jalanOrangeSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'じゃらん',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.jalanOrange,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const PrBadge(),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  data.title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '探す ↗',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.oceanBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _handleTap(BuildContext context, Uri url) async {
  final l10n = AppL10n.of(context);
  final opened = await AffiliateService.openExternalPrUrl(url);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.browserLaunchFailed),
      ),
    );
  }
}
