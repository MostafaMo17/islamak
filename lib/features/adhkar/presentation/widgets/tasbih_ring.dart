import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/shared/widgets/progress_ring.dart';

/// The count inside a gold ring that fills once per round.
class TasbihRing extends StatelessWidget {
  const TasbihRing({required this.session, super.key});

  final TasbihSession session;

  String get _caption {
    if (session.target == 0) return 'عدّ مفتوح';
    if (session.completedRounds == 0) return 'من ${session.target}';
    return 'الجولات المكتملة: ${session.completedRounds}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ProgressRing(
      progress: session.roundProgress,
      child: AspectRatio(
        aspectRatio: 1,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${session.count}'.toArabicDigits(),
                  style: AppTypography.counter(context).copyWith(fontSize: 84),
                ),
                Text(
                  _caption.toArabicDigits(),
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
