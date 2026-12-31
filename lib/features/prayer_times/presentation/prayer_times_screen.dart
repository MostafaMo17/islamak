import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/adhan_permission_notice.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/city_picker_sheet.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/next_prayer_hero.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/occasions_card.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/prayer_settings_sheet.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/prayer_timeline.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/silent_tip.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/tile_grid.dart';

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
        if (calendar != null) PrayerTimeline(calendar: calendar),
        CalmLinkCard(
          icon: Icons.notifications_active_outlined,
          title: 'إعدادات الأذان والأصوات',
          subtitle: 'صوت المؤذن والتنبيه قبل الأذان والصلاحيات',
          onTap: () => context.go(AppRoutes.adhan),
        ),
        TileGrid(
          children: [
            FeatureTile(
              icon: Icons.location_city_outlined,
              title: 'تغيير المدينة',
              subtitle: calendar?.location.label ?? 'أو موقعك الحالي',
              onTap: () => showCityPicker(context),
            ),
            FeatureTile(
              icon: Icons.explore_outlined,
              title: 'القبلة',
              subtitle: 'اتجاهها من موقعك',
              onTap: () => context.go(AppRoutes.qibla),
            ),
          ],
        ),
        const OccasionsCard(),
        const SilentTipCard(),
      ],
    );
  }
}
