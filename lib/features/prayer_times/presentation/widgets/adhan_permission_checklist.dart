import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';

/// Everything Android has to allow for a punctual adhan, with its live state
/// and a button for what is missing.
class AdhanPermissionChecklist extends ConsumerWidget {
  const AdhanPermissionChecklist({required this.permissions, super.key});

  final AdhanPermissions permissions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.read(adhanSchedulerServiceProvider);

    /// Settings pages are read again on return; a dialog answers right here.
    Future<void> ask(Future<void> Function() request) async {
      await request();
      ref.invalidate(adhanPermissionsProvider);
    }

    return Column(
      children: [
        _PermissionRow(
          icon: Icons.notifications_outlined,
          title: 'الإشعارات',
          reason: 'ليظهر الأذان ويمكنك إيقافه.',
          isGranted: permissions.notifications,
          actionLabel: 'سماح',
          onRequest: () => ask(service.askNotificationPermission),
        ),
        _PermissionRow(
          icon: Icons.alarm_outlined,
          title: 'المنبهات الدقيقة',
          reason: 'ليرن الأذان في دقيقته.',
          isGranted: permissions.exactAlarms,
          actionLabel: 'تفعيل',
          onRequest: () => ask(service.openExactAlarmSettings),
        ),
        _PermissionRow(
          icon: Icons.fullscreen_outlined,
          title: 'شاشة الأذان فوق القفل',
          reason: 'لتظهر والهاتف مقفل.',
          isGranted: permissions.fullScreenIntent,
          actionLabel: 'تفعيل',
          onRequest: () => ask(service.openFullScreenIntentSettings),
        ),
        _PermissionRow(
          icon: Icons.battery_saver_outlined,
          title: 'العمل دون قيود البطارية',
          reason: 'لئلا يوقف الهاتف الأذان ليوفّر الطاقة.',
          isGranted: permissions.batteryUnrestricted,
          actionLabel: 'تفعيل',
          onRequest: () => ask(service.requestBatteryExemption),
        ),
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.reason,
    required this.isGranted,
    required this.actionLabel,
    required this.onRequest,
  });

  final IconData icon;
  final String title;
  final String reason;
  final bool isGranted;
  final String actionLabel;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: isGranted ? scheme.primary : scheme.tertiary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    if (!isGranted)
                      Text(
                        'مطلوب',
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: scheme.tertiary,
                        ),
                      ),
                  ],
                ),
                Text(reason, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isGranted)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                Icon(Icons.check_circle, size: 18, color: scheme.primary),
                Text(
                  'مفعّل',
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            )
          else
            FilledButton.tonal(onPressed: onRequest, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
