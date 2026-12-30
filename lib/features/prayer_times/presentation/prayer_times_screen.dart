import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';

/// Skeleton of the prayer times tab. Phase 2A replaces the first card with the
/// day's times.
class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'المواقيت',
      children: [
        const CalmCard(
          child: AppStateView(
            icon: Icons.schedule_outlined,
            title: 'مواقيت الصلاة',
            message: 'تُحسب على جهازك حسب موقعك وطريقة الحساب التي تختارها.',
          ),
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
