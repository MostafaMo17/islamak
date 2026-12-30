import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/sadaqah/data/dedication_duas_data.dart';
import 'package:sakina/features/sadaqah/domain/dedication_dua.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/dedication_content.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/subtle_geometric_backdrop.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';

class SadaqahScreen extends StatelessWidget {
  const SadaqahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: AppConstants.dedicationLabel,
      children: [
        const _DedicationCard(),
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
                    onPressed: () => _copy(context, ref, _copyText),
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
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              tooltip: 'نسخ الدعاء',
              color: theme.colorScheme.tertiary,
              icon: const Icon(Icons.copy_outlined, size: 20),
              onPressed: () => _copy(context, ref, dua.text),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _copy(BuildContext context, WidgetRef ref, String text) async {
  unawaited(ref.read(hapticsServiceProvider).light());
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(const SnackBar(content: Text('تم النسخ')));
}
