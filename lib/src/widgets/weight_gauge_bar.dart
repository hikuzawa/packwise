import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 制限ライン（縦破線）付きの重量ゲージバー。
/// 制限内はトラベルミント、超過時はコーラルレッドで警告表示する。
class WeightGaugeBar extends StatelessWidget {
  final int currentGrams;
  final int limitGrams;
  final double height;

  const WeightGaugeBar({
    super.key,
    required this.currentGrams,
    required this.limitGrams,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final isUnlimited = limitGrams <= 0;
    final isOverWeight = !isUnlimited && currentGrams > limitGrams;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (isUnlimited) {
          final fillFraction = currentGrams <= 0 ? 0.0 : 0.45;
          return _buildTrack(
            width: width,
            fillFraction: fillFraction,
            fillColor: AppColors.oceanBlue,
            markerX: null,
          );
        }

        if (!isOverWeight) {
          final fraction = (currentGrams / limitGrams).clamp(0.0, 1.0);
          return _buildTrack(
            width: width,
            fillFraction: fraction,
            fillColor: AppColors.travelMint,
            markerX: null,
          );
        }

        // 超過時はバー全体を 100% 表示し、上限位置に縦破線マーカーを描く。
        final rawRatio = limitGrams / currentGrams;
        final markerFraction = rawRatio.clamp(0.55, 0.90);
        return _buildTrack(
          width: width,
          fillFraction: 1.0,
          fillColor: AppColors.coralRed,
          markerX: width * markerFraction,
        );
      },
    );
  }

  Widget _buildTrack({
    required double width,
    required double fillFraction,
    required Color fillColor,
    required double? markerX,
  }) {
    return SizedBox(
      height: height + 6,
      width: width,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              color: AppColors.subtleSurface,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
          FractionallySizedBox(
            widthFactor: fillFraction,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          ),
          if (markerX != null)
            Positioned(
              left: markerX - 1,
              top: 0,
              bottom: 0,
              child: CustomPaint(
                size: Size(2, height + 6),
                painter: _LimitMarkerPainter(),
              ),
            ),
        ],
      ),
    );
  }
}

class _LimitMarkerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.72)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dash = 3.0;
    const gap = 2.0;
    var y = 0.0;
    while (y < size.height) {
      final endY = (y + dash).clamp(0.0, size.height);
      canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, endY), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
