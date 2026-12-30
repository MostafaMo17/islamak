import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/share_card_theme.dart';
import 'package:sakina/features/share_card/domain/share_card_content.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// The card itself, always [width] wide so every phone exports the same image.
class ShareCard extends StatelessWidget {
  const ShareCard({
    required this.content,
    required this.theme,
    required this.showDedication,
    super.key,
  });

  static const double width = 360;

  final ShareCardContent content;
  final ShareCardTheme theme;
  final bool showDedication;

  /// Long passages get smaller letters rather than an endless card.
  double get _fontSize => switch (content.text.length) {
    < 90 => 26,
    < 220 => 22,
    < 500 => 18,
    _ => 15,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final caption = content.caption;
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        constraints: const BoxConstraints(minHeight: width),
        color: theme.background,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: SubtleGeometricBackdrop(gold: theme.gold)),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.gold),
                    borderRadius: BorderRadius.circular(AppRadius.field),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md + AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.md,
                children: [
                  Text(
                    content.text,
                    textAlign: TextAlign.center,
                    style: content.isQuran
                        ? AppTypography.quran(
                            fontSize: _fontSize,
                            color: theme.text,
                          )
                        : text.bodyLarge!.copyWith(
                            fontSize: _fontSize,
                            height: 1.9,
                            color: theme.text,
                          ),
                  ),
                  if (caption != null)
                    Text(
                      caption,
                      textAlign: TextAlign.center,
                      style: text.titleSmall!.copyWith(color: theme.gold),
                    ),
                  if (showDedication)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppConstants.dedicationFullLine,
                        style: text.labelSmall!.copyWith(color: theme.muted),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
