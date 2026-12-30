import 'package:material_ui/material_ui.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// Skeleton of the Mushaf tab. Phase 2B replaces the body with the reader.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'المصحف',
      children: [
        CalmCard(
          child: AppStateView(
            icon: Icons.menu_book_outlined,
            title: 'المصحف الشريف',
            message: 'القراءة والتفسير والبحث في الآيات دون اتصال بالإنترنت.',
          ),
        ),
      ],
    );
  }
}
