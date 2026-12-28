import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../models/trip.dart';
import '../providers/settings_provider.dart';
import '../providers/template_provider.dart';
import '../providers/trip_provider.dart';
import '../services/pro_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/affiliate_pr_cards.dart';
import '../widgets/boarding_pass_hero_card.dart';
import 'create_trip_screen.dart';
import 'trip_detail_screen.dart';

/// 旅行一覧（ホーム）画面（画面1 & 画面7準拠）。
class TripListScreen extends StatelessWidget {
  const TripListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer3<TripProvider, SettingsProvider, TemplateProvider>(
          builder: (context, tripProvider, settingsProvider, templateProvider, _) {
            final trips = tripProvider.trips;
            final settings = settingsProvider.settings;
            final isPro = context.watch<ProController>().isPro;

            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                        child: _BrandHeader(),
                      ),
                    ),
                    if (trips.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          child: _EmptyTripsCard(
                            onCreateTap: () => _openCreateTrip(context),
                          ),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    '次の出発',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: () =>
                                        _openDetail(context, trips.first.id),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 32),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      '詳細を見る',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              BoardingPassHeroCard(
                                trip: trips.first,
                                settings: settings,
                                onTap: () =>
                                    _openDetail(context, trips.first.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (trips.length > 1) ...[
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20, 24, 20, 10),
                            child: Text(
                              'その他の旅行',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          sliver: SliverList.separated(
                            itemCount: trips.length - 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, idx) {
                              final trip = trips[idx + 1];
                              return _CompactTripCard(
                                trip: trip,
                                settings: settings,
                                onTap: () => _openDetail(context, trip.id),
                                onSaveAsTemplate: () => _saveAsTemplate(
                                  context,
                                  trip,
                                  templateProvider,
                                  isPro,
                                ),
                                onDelete: () => _confirmDelete(
                                  context,
                                  tripProvider,
                                  trip,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                    if (!isPro)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                          child: HomeTravelSupportSection(
                            nextTrip: trips.isEmpty ? null : trips.first,
                          ),
                        ),
                      ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 98),
                    ),
                  ],
                ),
                Positioned(
                  right: 20,
                  bottom: 16,
                  child: FloatingActionButton.extended(
                    heroTag: 'create_trip_fab',
                    backgroundColor: AppColors.oceanBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    onPressed: () => _openCreateTrip(context),
                    icon: const Icon(Icons.add),
                    label: const Text(
                      '新しい旅を作成',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openCreateTrip(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CreateTripScreen()),
    );
  }

  void _openDetail(BuildContext context, String tripId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: tripId)),
    );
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

  void _confirmDelete(
    BuildContext context,
    TripProvider provider,
    Trip trip,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('旅行の削除'),
          content: Text('「${trip.name}」を削除してもよろしいですか？\nこの操作は取り消せません。'),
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
                provider.deleteTrip(trip.id);
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('「${trip.name}」を削除しました')),
                );
              },
              child: const Text(
                '削除',
                style: TextStyle(color: AppColors.coralRed),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.oceanBlueSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.luggage_outlined,
            size: 20,
            color: AppColors.oceanBlue,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'PackWise',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.oceanBlue,
            letterSpacing: -0.3,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
    );
  }
}

class _EmptyTripsCard extends StatelessWidget {
  final VoidCallback onCreateTap;

  const _EmptyTripsCard({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: AppColors.oceanBlueSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.luggage_outlined,
              size: 34,
              color: AppColors.oceanBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'まだ旅行が登録されていません',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '目的・気候・日数を選ぶだけで\n持ち物リストと重量を自動計算します。',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: onCreateTap,
            icon: const Icon(Icons.add),
            label: const Text('最初の旅を作成'),
          ),
        ],
      ),
    );
  }
}

class _CompactTripCard extends StatelessWidget {
  final Trip trip;
  final AppSettings settings;
  final VoidCallback onTap;
  final VoidCallback onSaveAsTemplate;
  final VoidCallback onDelete;

  const _CompactTripCard({
    required this.trip,
    required this.settings,
    required this.onTap,
    required this.onSaveAsTemplate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('M/d', 'ja_JP');
    final isOverWeight = trip.isOverWeight;
    final isDone = trip.progressPercent == 100 && trip.totalItemCount > 0;
    final overGrams = (trip.totalWeightGrams - trip.weightLimitGrams).abs();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      trip.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isOverWeight)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.coralRedSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${settings.formatWeight(overGrams, decimals: 1)} 超過',
                        style: tabularStyle(
                          const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.coralRed,
                          ),
                        ),
                      ),
                    )
                  else if (isDone)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.travelMintSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '準備完了',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.travelMint,
                        ),
                      ),
                    ),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_horiz,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onSelected: (value) {
                      if (value == 'template') {
                        onSaveAsTemplate();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'template',
                        child: Text('テンプレートに保存'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          '削除',
                          style: TextStyle(color: AppColors.coralRed),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                '${dateFormat.format(trip.departureDate)} ・ ${trip.durationDays}日間',
                style: tabularStyle(
                  const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    _Tag(label: trip.purpose),
                    const SizedBox(width: 6),
                    _Tag(label: trip.climate),
                    const Spacer(),
                    Text(
                      '${trip.progressPercent}%',
                      style: tabularStyle(
                        TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDone
                              ? AppColors.travelMint
                              : AppColors.oceanBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(width: 1, height: 12, color: AppColors.cardBorder),
                    const SizedBox(width: 8),
                    Text(
                      '${settings.formatWeight(trip.totalWeightGrams, decimals: 1)}'
                      '${trip.weightLimitGrams > 0 ? ' / ${settings.formatLimit(trip.weightLimitGrams)}' : ''}',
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

class _Tag extends StatelessWidget {
  final String label;

  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.subtleSurface,
        borderRadius: BorderRadius.circular(7),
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
