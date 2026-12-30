import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton screen: navigation target only.
class FiqhScreen extends StatelessWidget {
  const FiqhScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'الفقه الميسّر',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.school_outlined,
            title: 'مسائل ميسّرة',
            message: 'أحكام العبادات بعبارة سهلة، مع المفضلة.',
          ),
        ),
      ],
    );
  }
}
