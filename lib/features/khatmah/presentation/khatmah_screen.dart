import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton screen: navigation target only.
class KhatmahScreen extends StatelessWidget {
  const KhatmahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'الختمة',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.event_note_outlined,
            title: 'وِردك اليومي',
            message: 'خطة قراءة تقسّم المصحف على الأيام التي تختارها.',
          ),
        ),
      ],
    );
  }
}
