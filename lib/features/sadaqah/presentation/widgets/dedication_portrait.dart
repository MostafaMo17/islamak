import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/subtle_geometric_backdrop.dart';

enum PortraitFrameShape { arch, circle }

/// The dedication photo inside a double gold ring.
class DedicationPortrait extends StatefulWidget {
  const DedicationPortrait({
    required this.width,
    this.shape = PortraitFrameShape.arch,
    super.key,
  });

  /// Outer width. An arch is a quarter taller than it is wide.
  final double width;
  final PortraitFrameShape shape;

  @override
  State<DedicationPortrait> createState() => _DedicationPortraitState();
}

class _DedicationPortraitState extends State<DedicationPortrait> {
  static const double _ringWidth = 1.5;
  static const double _ringGap = 5;
  static const double _archBottomRadius = 20;

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    precacheImage(
      const AssetImage(AppConstants.dedicationPhotoAsset),
      context,
      // A missing photo is handled by the placeholder below.
      onError: (_, _) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width;
    final scheme = Theme.of(context).colorScheme;
    final innerRadius = _borderRadius(inset: _ringWidth + _ringGap);
    return Container(
      width: width,
      height: widget.shape == PortraitFrameShape.arch ? width * 1.25 : width,
      padding: const EdgeInsets.all(_ringGap),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: _borderRadius(),
        border: Border.all(color: scheme.secondary, width: _ringWidth),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.08),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: innerRadius),
        foregroundDecoration: BoxDecoration(
          borderRadius: innerRadius,
          border: Border.all(
            color: scheme.secondary.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Image.asset(
          AppConstants.dedicationPhotoAsset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          // The name is written next to the photo.
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const DedicationPortraitPlaceholder(),
        ),
      ),
    );
  }

  /// [inset] keeps the inner ring concentric with the outer one.
  BorderRadius _borderRadius({double inset = 0}) {
    final dome = Radius.circular(widget.width / 2 - inset);
    return switch (widget.shape) {
      PortraitFrameShape.circle => BorderRadius.all(dome),
      PortraitFrameShape.arch => BorderRadius.vertical(
        top: dome,
        bottom: Radius.circular(_archBottomRadius - inset),
      ),
    };
  }
}

/// Shown while the photo file is missing: a gold crescent in a star, on lapis.
class DedicationPortraitPlaceholder extends StatelessWidget {
  const DedicationPortraitPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // In dark mode `primary` is a light blue; the container is the deep one.
    final lapis = scheme.brightness == Brightness.light
        ? scheme.primary
        : scheme.primaryContainer;
    return CustomPaint(
      painter: _CrescentPainter(background: lapis, gold: scheme.secondary),
      child: const SizedBox.expand(),
    );
  }
}

class _CrescentPainter extends CustomPainter {
  const _CrescentPainter({required this.background, required this.gold});

  final Color background;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final unit = size.shortestSide;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = gold;

    final moon = Rect.fromCircle(center: center, radius: unit * 0.13);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(moon),
      Path()..addOval(moon.shift(Offset(unit * 0.06, -unit * 0.03))),
    );

    canvas
      ..drawRect(Offset.zero & size, Paint()..color = background)
      ..drawPath(eightPointStar(center, unit * 0.34), line)
      ..drawPath(crescent, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(_CrescentPainter oldDelegate) =>
      oldDelegate.background != background || oldDelegate.gold != gold;
}
