import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton screen: navigation target only.
class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'الأدعية',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.volunteer_activism_outlined,
            title: 'أدعية مختارة',
            message: 'أدعية من القرآن والسنة، مع المفضلة.',
          ),
        ),
      ],
    );
  }
}
