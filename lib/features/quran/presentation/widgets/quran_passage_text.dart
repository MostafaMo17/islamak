import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';

/// The verified text of a passage, or a calm note while the Quran data has not
/// been imported.
class QuranPassageText extends ConsumerWidget {
  const QuranPassageText({
    required this.quranRef,
    required this.fontSize,
    super.key,
  });

  final QuranRef quranRef;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final passage = ref.watch(quranPassageProvider(quranRef));
    final text = passage.value;
    if (text == null) {
      return Text(
        passage.isLoading ? '' : 'يظهر النص هنا بعد إضافة المصحف الموثّق.',
        style: theme.textTheme.bodySmall,
      );
    }
    return Text(
      text,
      style: AppTypography.quran(
        fontSize: fontSize,
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
