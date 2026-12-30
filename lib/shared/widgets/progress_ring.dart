import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// A gold ring around [child] that animates to [progress], from 0 to 1.
class ProgressRing extends StatelessWidget {
  const ProgressRing({required this.progress, required this.child, super.key});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress),
      duration: AppMotion.standard,
      curve: AppMotion.curve,
      builder: (context, progress, child) => CustomPaint(
        painter: _RingPainter(
          progress: progress,
          gold: scheme.secondary,
          track: scheme.outlineVariant,
        ),
        child: child,
      ),
      child: child,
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
