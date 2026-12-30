import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_theme.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/lapis_theme.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// The one card that stands out on a screen: deep lapis with a gold lattice, the
/// same in light and dark mode. Everything inside gets the dark theme, so text
/// and icons need no colours of their own.
class LapisCard extends StatelessWidget {
  const LapisCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: LapisTheme.gradient,
            ),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: LapisTheme.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: SubtleGeometricBackdrop(gold: LapisTheme.lattice),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Padding(padding: padding, child: child),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
