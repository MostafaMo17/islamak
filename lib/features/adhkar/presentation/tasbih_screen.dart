import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton screen: navigation target only.
class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'التسبيح',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.touch_app_outlined,
            title: 'المسبحة',
            message: 'عدّاد بملء الشاشة يحفظ كل تسبيحة.',
          ),
        ),
      ],
    );
  }
}
