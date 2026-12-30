import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';

/// The count inside a gold ring that fills once per round.
class TasbihRing extends StatelessWidget {
  const TasbihRing({required this.session, super.key});

  final TasbihSession session;

  String get _caption {
    if (session.target == 0) return 'عدّ مفتوح';
    if (session.completedRounds == 0) return 'من ${session.target}';
    return 'الجولات المكتملة: ${session.completedRounds}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: session.roundProgress),
      duration: AppMotion.standard,
      curve: AppMotion.curve,
      builder: (context, progress, child) => CustomPaint(
        painter: _RingPainter(
          progress: progress,
          gold: theme.colorScheme.secondary,
          track: theme.colorScheme.outlineVariant,
        ),
        child: child,
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${session.count}'.toArabicDigits(),
                  style: AppTypography.counter(context).copyWith(fontSize: 84),
                ),
                Text(
                  _caption.toArabicDigits(),
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.gold,
    required this.track,
  });

  static const double _stroke = 6;

  final double progress;
  final Color gold;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        ring,
        -pi / 2,
        2 * pi * progress,
        false,
        paint..color = gold,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.gold != gold ||
      oldDelegate.track != track;
}
