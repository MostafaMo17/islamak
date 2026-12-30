import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/icon_medallion.dart';
import 'package:sakina/shared/widgets/thin_progress_bar.dart';

/// Two equal columns. Both tiles of a row are as tall as the taller one, also
/// with large text. A last odd tile fills its row.
class TileGrid extends StatelessWidget {
  const TileGrid({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.md - AppSpacing.xs,
      children: [
        for (var i = 0; i < children.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md - AppSpacing.xs,
              children: [
                for (final child in children.skip(i).take(2))
                  Expanded(child: child),
              ],
            ),
          ),
      ],
    );
  }
}

/// One destination: icon, name, a word about it, and how far along it is.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.progress,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// 0 to 1, or `null` for no bar.
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final progress = this.progress;
    return CalmCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconMedallion(icon),
          const SizedBox(height: AppSpacing.md - AppSpacing.xs),
          Text(title, style: text.titleMedium),
          if (subtitle != null) Text(subtitle, style: text.bodySmall),
          if (progress != null) ...[
            const Spacer(),
            const SizedBox(height: AppSpacing.sm),
            ThinProgressBar(progress),
          ],
        ],
      ),
    );
  }
}
