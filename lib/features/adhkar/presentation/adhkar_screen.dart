import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton screen: navigation target only.
class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'الأذكار',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.wb_twilight_outlined,
            title: 'أذكار اليوم والليلة',
            message: 'أذكار الصباح والمساء مع حفظ تقدّمك اليومي.',
          ),
        ),
      ],
    );
  }
}
