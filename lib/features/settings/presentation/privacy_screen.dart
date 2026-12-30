import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/settings/domain/privacy_policy.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppPage(
      title: 'الخصوصية',
      children: [
        for (final section in privacyPolicy)
          CalmCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Text(section.title, style: text.titleMedium),
                Text(section.body, style: text.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }
}
