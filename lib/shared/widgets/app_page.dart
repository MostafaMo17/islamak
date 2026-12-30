import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// Standard screen: centred title and an evenly spaced, scrollable column.
class AppPage extends StatelessWidget {
  const AppPage({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, index) => children[index],
      ),
    );
  }
}
