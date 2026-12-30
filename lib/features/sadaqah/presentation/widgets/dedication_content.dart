import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/dedication_portrait.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/subtle_geometric_backdrop.dart';

/// Heading, portrait, name and prayer: the same on the splash and the screen.
class DedicationContent extends StatelessWidget {
  const DedicationContent({required this.portraitWidth, super.key});

  final double portraitWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _OrnamentalDivider(),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppConstants.dedicationHeading,
          style: AppTypography.goldHeading(context),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        DedicationPortrait(width: portraitWidth),
        const SizedBox(height: AppSpacing.lg),
        // Shrinks a little instead of leaving the last name alone on a line.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppConstants.dedicationName,
            maxLines: 1,
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Text(
            AppConstants.dedicationPrayerLine,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _OrnamentalDivider extends StatelessWidget {
  const _OrnamentalDivider();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(140, 12),
      painter: _OrnamentalDividerPainter(
        Theme.of(context).colorScheme.secondary,
      ),
    );
  }
}

/// A small star between two hairlines that fade outwards.
class _OrnamentalDividerPainter extends CustomPainter {
  const _OrnamentalDividerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final faded = color.withValues(alpha: 0);
    final line = Paint()
      ..strokeWidth = 1
      ..shader = LinearGradient(
        colors: [faded, color, color, faded],
        stops: const [0, 0.4, 0.6, 1],
      ).createShader(Offset.zero & size);
    const gap = 12.0;
    canvas
      ..drawLine(Offset(0, center.dy), Offset(center.dx - gap, center.dy), line)
      ..drawLine(
        Offset(center.dx + gap, center.dy),
        Offset(size.width, center.dy),
        line,
      )
      ..drawPath(
        eightPointStar(center, size.height / 2),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_OrnamentalDividerPainter oldDelegate) =>
      oldDelegate.color != color;
}
