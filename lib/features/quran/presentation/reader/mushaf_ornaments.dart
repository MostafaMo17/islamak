import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// The illuminated border of a Mushaf page: two rules with a band of small
/// stars between them, and a larger star in every corner.
class MushafFramePainter extends CustomPainter {
  const MushafFramePainter({required this.gold, required this.paper});

  /// Space between the edge of the frame and the text inside it.
  static const double thickness = 12;

  final Color gold;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = (Offset.zero & size).deflate(1);
    final inner = outer.deflate(thickness - 3);
    final middle = outer.deflate((thickness - 3) / 2);
    final rule = Paint()
      ..style = PaintingStyle.stroke
      ..color = gold.withValues(alpha: 0.85);
    canvas
      ..drawDRRect(
        RRect.fromRectXY(outer, 3, 3),
        RRect.fromRectXY(inner, 1, 1),
        Paint()..color = gold.withValues(alpha: 0.10),
      )
      ..drawRRect(RRect.fromRectXY(outer, 3, 3), rule..strokeWidth = 1.2)
      ..drawRRect(RRect.fromRectXY(inner, 1, 1), rule..strokeWidth = 0.6);

    final ornament = Path();
    void addRow(Offset from, Offset to) {
      final length = (to - from).distance;
      final count = max(1, (length / 15).round());
      for (var i = 1; i < count; i++) {
        final point = Offset.lerp(from, to, i / count)!;
        if (i.isOdd) {
          ornament.addPath(eightPointStar(point, 2.6), Offset.zero);
        } else {
          ornament.addOval(Rect.fromCircle(center: point, radius: 0.9));
        }
      }
    }

    addRow(middle.topLeft, middle.topRight);
    addRow(middle.bottomLeft, middle.bottomRight);
    addRow(middle.topLeft, middle.bottomLeft);
    addRow(middle.topRight, middle.bottomRight);
    canvas.drawPath(ornament, Paint()..color = gold.withValues(alpha: 0.75));

    for (final corner in [
      middle.topLeft,
      middle.topRight,
      middle.bottomLeft,
      middle.bottomRight,
    ]) {
      canvas
        ..drawPath(eightPointStar(corner, 9), Paint()..color = paper)
        ..drawPath(eightPointStar(corner, 9), rule..strokeWidth = 1)
        ..drawPath(eightPointStar(corner, 4), Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(MushafFramePainter oldDelegate) =>
      oldDelegate.gold != gold || oldDelegate.paper != paper;
}

/// A cartouche with pointed ends, for the title of a surah.
class CartouchePainter extends CustomPainter {
  const CartouchePainter(this.gold);

  final Color gold;

  static Path _outline(Rect rect) {
    final tip = rect.height * 0.45;
    return Path()
      ..moveTo(rect.left, rect.center.dy)
      ..quadraticBezierTo(
        rect.left + tip * 0.8,
        rect.center.dy - rect.height * 0.1,
        rect.left + tip,
        rect.top,
      )
      ..lineTo(rect.right - tip, rect.top)
      ..quadraticBezierTo(
        rect.right - tip * 0.8,
        rect.center.dy - rect.height * 0.1,
        rect.right,
        rect.center.dy,
      )
      ..quadraticBezierTo(
        rect.right - tip * 0.8,
        rect.center.dy + rect.height * 0.1,
        rect.right - tip,
        rect.bottom,
      )
      ..lineTo(rect.left + tip, rect.bottom)
      ..quadraticBezierTo(
        rect.left + tip * 0.8,
        rect.center.dy + rect.height * 0.1,
        rect.left,
        rect.center.dy,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outer = (Offset.zero & size).deflate(1);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = gold;
    canvas
      ..drawPath(_outline(outer), Paint()..color = gold.withValues(alpha: 0.13))
      ..drawPath(_outline(outer), line..strokeWidth = 1.2)
      ..drawPath(_outline(outer.deflate(3)), line..strokeWidth = 0.5);
    for (final x in [outer.left + 13, outer.right - 13]) {
      canvas.drawPath(
        eightPointStar(Offset(x, outer.center.dy), 3.5),
        Paint()..color = gold,
      );
    }
  }

  @override
  bool shouldRepaint(CartouchePainter oldDelegate) => oldDelegate.gold != gold;
}
