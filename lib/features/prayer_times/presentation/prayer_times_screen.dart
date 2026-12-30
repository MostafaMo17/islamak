import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/adhan_permission_notice.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/city_picker_sheet.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/next_prayer_hero.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/prayer_settings_sheet.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/prayer_timeline.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';

class PrayerTimesScreen extends ConsumerWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(prayerCalendarProvider).value;
    return AppPage(
      title: 'المواقيت',
      actions: [
        IconButton(
          tooltip: 'إعدادات المواقيت',
          icon: const Icon(Icons.tune_outlined),
          onPressed: () => showPrayerSettings(context),
        ),
      ],
      children: [
        const NextPrayerHero(),
        if (AdhanPermissionNotice.isNeeded(ref)) const AdhanPermissionNotice(),
        if (calendar != null) ...[
          PrayerTimeline(calendar: calendar),
          CalmLinkCard(
            icon: Icons.location_city_outlined,
            title: 'تغيير المدينة',
            subtitle: calendar.location.label,
            onTap: () => showCityPicker(context),
          ),
        ],
        CalmLinkCard(
          icon: Icons.notifications_active_outlined,
          title: 'الأذان',
          subtitle: 'صوت المؤذن والتنبيه والصلاحيات',
          onTap: () => context.go(AppRoutes.adhan),
        ),
        CalmLinkCard(
          icon: Icons.explore_outlined,
          title: 'القبلة',
          subtitle: 'اتجاه القبلة من موقعك',
          onTap: () => context.go(AppRoutes.qibla),
        ),
      ],
    );
  }
}
