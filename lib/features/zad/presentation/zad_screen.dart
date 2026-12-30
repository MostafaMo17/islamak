import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';

/// Links only. Each destination belongs to its own feature.
class ZadScreen extends StatelessWidget {
  const ZadScreen({super.key});

  static const List<
    ({IconData icon, String title, String subtitle, String route})
  >
  _links = [
    (
      icon: Icons.nightlight_outlined,
      title: AppConstants.dedicationLabel,
      subtitle: AppConstants.dedicationPersonLine,
      route: AppRoutes.sadaqah,
    ),
    (
      icon: Icons.wb_twilight_outlined,
      title: 'الأذكار',
      subtitle: 'الصباح والمساء وسائر اليوم',
      route: AppRoutes.adhkar,
    ),
    (
      icon: Icons.touch_app_outlined,
      title: 'المسبحة',
      subtitle: 'تحفظ عدد كل ذكر',
      route: AppRoutes.tasbih,
    ),
    (
      icon: Icons.volunteer_activism_outlined,
      title: 'الأدعية',
      subtitle: 'من القرآن والسنة',
      route: AppRoutes.duas,
    ),
    (
      icon: Icons.event_note_outlined,
      title: 'خطة الختمة',
      subtitle: 'وِرد يومي حتى تختم',
      route: AppRoutes.khatmah,
    ),
    (
      icon: Icons.school_outlined,
      title: 'الفقه المبسط',
      subtitle: 'أحكام العبادات بعبارة سهلة',
      route: AppRoutes.fiqh,
    ),
    (
      icon: Icons.explore_outlined,
      title: 'القبلة',
      subtitle: 'اتجاهها من مدينتك',
      route: AppRoutes.qibla,
    ),
    (
      icon: Icons.settings_outlined,
      title: 'الإعدادات',
      subtitle: 'المظهر والأذان والنسخ الاحتياطي',
      route: AppRoutes.settings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'الزاد',
      children: [
        for (final link in _links)
          CalmLinkCard(
            icon: link.icon,
            title: link.title,
            subtitle: link.subtitle,
            onTap: () => context.go(link.route),
          ),
      ],
    );
  }
}
