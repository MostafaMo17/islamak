import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/dedication_portrait.dart';
import 'package:sakina/shared/widgets/ornamental_divider.dart';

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
        const OrnamentalDivider(),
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
