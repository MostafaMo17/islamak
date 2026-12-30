import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// A quiet gold line. Moves softly when [value] changes.
class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar(this.value, {super.key});

  /// 0 to 1.
  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: AppMotion.standard,
      curve: AppMotion.curve,
      builder: (_, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 4,
        color: scheme.secondary,
        backgroundColor: scheme.outlineVariant,
        borderRadius: BorderRadius.circular(2),
        stopIndicatorRadius: 0,
        trackGap: 0,
      ),
    );
  }
}
