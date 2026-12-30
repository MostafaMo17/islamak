import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// Compass card with a gold needle towards the qibla. North is up until a
/// [heading] turns the whole card.
class QiblaDial extends StatefulWidget {
  const QiblaDial({
    required this.bearing,
    required this.heading,
    this.isFacing = false,
    super.key,
  });

  final double bearing;

  /// Where the top of the phone points, or `null` without a compass.
  final double? heading;

  /// Lights the ring up.
  final bool isFacing;

  @override
  State<QiblaDial> createState() => _QiblaDialState();
}

class _QiblaDialState extends State<QiblaDial> {
  /// Heading without the jump from 359 to 0, so the card turns the short way.
  late double _continuous = widget.heading ?? 0;

  @override
  void didUpdateWidget(QiblaDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final change = ((widget.heading ?? 0) - _continuous) % 360;
    _continuous += change > 180 ? change - 360 : change;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedRotation(
        turns: -_continuous / 360,
        duration: AppMotion.standard,
        curve: AppMotion.curve,
        child: CustomPaint(
          painter: _DialPainter(
            bearing: widget.bearing,
            isFacing: widget.isFacing,
            face: theme.colorScheme.surface.withValues(alpha: 0.6),
            line: theme.colorScheme.outlineVariant,
            ink: theme.colorScheme.onSurfaceVariant,
            lapis: theme.colorScheme.primary,
            kaaba: theme.colorScheme.onPrimary,
            gold: theme.colorScheme.secondary,
            labelStyle: theme.textTheme.titleSmall!,
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.bearing,
    required this.isFacing,
    required this.face,
    required this.line,
    required this.ink,
    required this.lapis,
    required this.kaaba,
    required this.gold,
    required this.labelStyle,
  });

  /// North, east, south and west. East is on the right in every language.
  static const List<String> _directions = ['شمال', 'شرق', 'جنوب', 'غرب'];

  final double bearing;
  final bool isFacing;
  final Color face;
  final Color line;
  final Color ink;
  final Color lapis;
  final Color kaaba;
  final Color gold;
  final TextStyle labelStyle;

  /// Unit vector of a compass direction: 0 is up, 90 is right.
  static Offset _towards(double degrees) =>
      Offset.fromDirection((degrees - 90) * pi / 180);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 2;
    canvas
      ..drawCircle(center, radius, Paint()..color = face)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isFacing ? 4 : 1.5
          ..color = gold,
      )
      ..drawCircle(
        center,
        radius - 6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = gold.withValues(alpha: 0.5),
      )
      ..drawPath(
        eightPointStar(center, radius * 0.42),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = line,
      );

    for (var degrees = 0; degrees < 360; degrees += 15) {
      final isMajor = degrees % 45 == 0;
      final direction = _towards(degrees.toDouble());
      canvas.drawLine(
        center + direction * (radius - 12),
        center + direction * (radius - (isMajor ? 24 : 18)),
        Paint()
          ..strokeWidth = isMajor ? 1.5 : 1
          ..color = isMajor ? ink : line,
      );
    }

    for (final (index, label) in _directions.indexed) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: labelStyle.copyWith(color: index == 0 ? lapis : ink),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      painter
        ..paint(
          canvas,
          center +
              _towards(index * 90) * (radius - 44) -
              painter.size.center(Offset.zero),
        )
        ..dispose();
    }

    _paintNeedle(canvas, center, radius);
  }

  void _paintNeedle(Canvas canvas, Offset center, double radius) {
    final tip = _towards(bearing);
    final side = Offset(-tip.dy, tip.dx);
    final end = center + tip * (radius * 0.6);
    canvas
      ..drawPath(
        Path()
          ..moveTo(end.dx, end.dy)
          ..lineTo((center + side * 8).dx, (center + side * 8).dy)
          ..lineTo((center - tip * 18).dx, (center - tip * 18).dy)
          ..lineTo((center - side * 8).dx, (center - side * 8).dy)
          ..close(),
        Paint()..color = gold,
      )
      ..drawCircle(center, 5, Paint()..color = lapis);

    // The Kaaba at the rim: a dark cube with a gold band.
    canvas
      ..save()
      ..translate(
        (center + tip * (radius - 12)).dx,
        (center + tip * (radius - 12)).dy,
      )
      ..rotate(bearing * pi / 180);
    final cube = Rect.fromCenter(center: Offset.zero, width: 20, height: 20);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(cube, const Radius.circular(3)),
        Paint()..color = kaaba,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(cube, const Radius.circular(3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = gold,
      )
      ..drawRect(
        Rect.fromLTWH(cube.left, cube.top + 5, cube.width, 3),
        Paint()..color = gold,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      oldDelegate.bearing != bearing ||
      oldDelegate.isFacing != isFacing ||
      oldDelegate.face != face ||
      oldDelegate.lapis != lapis;
}
