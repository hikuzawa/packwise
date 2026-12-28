import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// PackWise Pro（買い切り ¥480・サブスクなし）案内カード。
class ProUpgradeCard extends StatelessWidget {
  final bool isPro;
  final VoidCallback onUpgradeTap;
  final VoidCallback onRestoreTap;

  const ProUpgradeCard({
    super.key,
    required this.isPro,
    required this.onUpgradeTap,
    required this.onRestoreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPro ? AppColors.travelMint : AppColors.oceanBlue,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: isPro ? AppColors.travelMintSoft : AppColors.oceanBlueSoft,
            child: Row(
              children: [
                Icon(
                  isPro ? Icons.verified : Icons.workspace_premium_outlined,
                  size: 20,
                  color: isPro ? AppColors.travelMint : AppColors.oceanBlue,
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'PackWise Pro',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isPro ? '有効化済み' : '買い切り ¥480・サブスクなし',
                    style: tabularStyle(
                      TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isPro ? AppColors.travelMint : AppColors.oceanBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _BenefitRow(text: '広告・PRカードを完全非表示'),
                const SizedBox(height: 8),
                const _BenefitRow(text: 'マイテンプレート無制限保存'),
                const SizedBox(height: 8),
                const _BenefitRow(text: 'CSV書き出し・バックアップ'),
                if (!isPro) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: onUpgradeTap,
                    child: const Text('Proにアップグレード'),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: onRestoreTap,
                      child: const Text(
                        '購入を復元',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  const Text(
                    'すべてのPro機能をご利用いただけます。',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.travelMint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final String text;

  const _BenefitRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: 18,
          color: AppColors.travelMint,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
