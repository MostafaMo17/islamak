import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// A small star between two hairlines that fade outwards.
class OrnamentalDivider extends StatelessWidget {
  const OrnamentalDivider({this.color, super.key});

  /// Defaults to the theme's decorative gold.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(140, 12),
      painter: _OrnamentalDividerPainter(
        color ?? Theme.of(context).colorScheme.secondary,
      ),
    );
  }
}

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
