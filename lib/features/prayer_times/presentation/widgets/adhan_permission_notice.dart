import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Appears only while Android would keep the adhan from ringing on time.
class AdhanPermissionNotice extends ConsumerWidget {
  /// A card that explains, for the prayer times screen.
  const AdhanPermissionNotice({super.key}) : _isCompact = false;

  /// One quiet line, for the home screen.
  const AdhanPermissionNotice.compact({super.key}) : _isCompact = true;

  final bool _isCompact;

  /// Whether there is anything to show: a city, but not every permission.
  static bool isNeeded(WidgetRef ref) {
    final hasCity = ref.watch(prayerLocationProvider).value != null;
    final permissions = ref.watch(adhanPermissionsProvider).value;
    return hasCity && permissions != null && !permissions.isAdhanReady;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    void open() => context.go(AppRoutes.adhan);
    if (_isCompact) {
      return Center(
        child: ActionChip(
          avatar: Icon(
            Icons.notifications_paused_outlined,
            color: theme.colorScheme.tertiary,
          ),
          label: const Text('الأذان يحتاج إلى إذن'),
          onPressed: open,
        ),
      );
    }
    return CalmCard(
      onTap: open,
      child: Row(
        children: [
          Icon(
            Icons.notifications_paused_outlined,
            color: theme.colorScheme.tertiary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('أكمل إعداد الأذان', style: theme.textTheme.titleSmall),
                Text(
                  'ينقصه إذن ليرن في وقته.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
