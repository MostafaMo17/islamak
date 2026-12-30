import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Outline of an eight-pointed star with a tip at each compass point.
Path eightPointStar(Offset center, double radius) {
  // The valleys of two overlapping squares.
  final innerRadius = radius * cos(pi / 4) / cos(pi / 8);
  final points = [
    for (var i = 0; i < 16; i++)
      center +
          Offset.fromDirection(i * pi / 8, i.isEven ? radius : innerRadius),
  ];
  return Path()..addPolygon(points, true);
}

/// Barely visible star-and-cross lattice in gold. Fills its parent.
class SubtleGeometricBackdrop extends StatelessWidget {
  const SubtleGeometricBackdrop({this.gold, super.key});

  /// Defaults to the theme's decorative gold.
  final Color? gold;

  static const double opacity = 0.06;

  @override
  Widget build(BuildContext context) {
    final color = (gold ?? Theme.of(context).colorScheme.secondary).withValues(
      alpha: opacity,
    );
    return RepaintBoundary(
      child: CustomPaint(
        // The painter never repaints, so a theme change needs a new one.
        key: ValueKey(color),
        painter: _LatticePainter(color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _LatticePainter extends CustomPainter {
  const _LatticePainter(this.color);

  static const double _cell = 72;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Neighbouring stars touch at their tips; the gaps form the crosses.
    final lattice = Path();
    for (var y = 0.0; y < size.height + _cell; y += _cell) {
      for (var x = 0.0; x < size.width + _cell; x += _cell) {
        lattice.addPath(eightPointStar(Offset(x, y), _cell / 2), Offset.zero);
      }
    }
    canvas
      ..clipRect(Offset.zero & size)
      ..drawPath(
        lattice,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_LatticePainter oldDelegate) => false;
}
