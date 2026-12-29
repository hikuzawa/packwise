import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_l10n.dart';
import '../theme/app_theme.dart';

/// パッキング進捗率を表示する円形リングインジケーター。
class ProgressRing extends StatelessWidget {
  final double progress;
  final int packedCount;
  final int totalCount;
  final double size;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.packedCount,
    required this.totalCount,
    this.size = 84,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final ringColor = percent == 100 && totalCount > 0
        ? AppColors.travelMint
        : AppColors.oceanBlue;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ProgressRingPainter(
              progress: clamped,
              color: ringColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: tabularStyle(
                  const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.ringCountLabel(packedCount, totalCount),
                style: tabularStyle(
                  const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _ProgressRingPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = AppColors.subtleSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
