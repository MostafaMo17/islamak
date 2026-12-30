import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton of the qibla screen. Phase 2A adds the compass.
class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'القبلة',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.explore_outlined,
            title: 'اتجاه القبلة',
            message: 'حدِّد موقعك لعرض الاتجاه.',
          ),
        ),
      ],
    );
  }
}
