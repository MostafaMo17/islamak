import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/sadaqah/data/dedication_duas_data.dart';
import 'package:sakina/features/sadaqah/domain/dedication_dua.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/dedication_content.dart';
import 'package:sakina/features/share_card/share_card.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/copy_text.dart';
import 'package:sakina/shared/widgets/section_header.dart';
import 'package:sakina/shared/widgets/share_app_button.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

class SadaqahScreen extends StatelessWidget {
  const SadaqahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: AppConstants.dedicationLabel,
      children: [
        const _DedicationCard(),
        const ShareAppButton(),
        const SectionHeader('أدعية للمتوفى'),
        for (final dua in dedicationDuas) _DuaCard(dua),
      ],
    );
  }
}

class _DedicationCard extends ConsumerWidget {
  const _DedicationCard();

  static const String _copyText =
      '${AppConstants.dedicationFullLine}\n${AppConstants.dedicationPrayerLine}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          const Positioned.fill(child: SubtleGeometricBackdrop()),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: Column(
                children: [
                  const DedicationContent(portraitWidth: 200),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.tonalIcon(
                    onPressed: () => copyText(context, ref, _copyText),
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('نسخ نص الإهداء'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends ConsumerWidget {
  const _DuaCard(this.dua);

  final DedicationDua dua;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(dua.text, style: theme.textTheme.bodyLarge!.copyWith(height: 2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'نسخ الدعاء',
                color: theme.colorScheme.tertiary,
                icon: const Icon(Icons.copy_outlined, size: 20),
                onPressed: () => copyText(context, ref, dua.text),
              ),
              IconButton(
                tooltip: 'مشاركة كبطاقة صورة',
                color: theme.colorScheme.tertiary,
                icon: const Icon(Icons.image_outlined, size: 20),
                onPressed: () =>
                    showShareCard(context, ShareCardContent(text: dua.text)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
