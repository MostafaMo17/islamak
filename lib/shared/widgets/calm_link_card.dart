import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/icon_medallion.dart';
import 'package:sakina/shared/widgets/thin_progress_bar.dart';

/// A [CalmCard] row that opens another screen.
class CalmLinkCard extends StatelessWidget {
  const CalmLinkCard({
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
    final theme = Theme.of(context);
    final subtitle = this.subtitle;
    final progress = this.progress;
    return CalmCard(
      onTap: onTap,
      child: Row(
        children: [
          IconMedallion(icon),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (subtitle != null)
                  Text(subtitle, style: theme.textTheme.bodySmall),
                if (progress != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ThinProgressBar(progress),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
