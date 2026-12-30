import 'package:material_ui/material_ui.dart';

/// An icon on a soft lapis disc.
class IconMedallion extends StatelessWidget {
  const IconMedallion(this.icon, {this.size = 44, super.key});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primaryContainer,
        ),
        child: Icon(icon, size: size / 2, color: scheme.onPrimaryContainer),
      ),
    );
  }
}
