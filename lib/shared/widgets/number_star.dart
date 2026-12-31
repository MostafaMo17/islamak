import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// A number inside a gold eight-pointed star, like in the index of a Mushaf.
class NumberStar extends StatelessWidget {
  const NumberStar(this.number, {super.key});

  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox.square(
      dimension: 40,
      child: CustomPaint(
        painter: _StarPainter(theme.colorScheme.secondary),
        child: Center(
          child: MediaQuery.withNoTextScaling(
            child: Text(
              '$number'.toArabicDigits(),
              style: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.gold);

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      eightPointStar(size.center(Offset.zero), size.shortestSide / 2 - 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = gold,
    );
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.gold != gold;
}
