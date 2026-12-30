import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/presentation/widgets/quran_import_sheet.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';

/// Settings entry: what is imported, and a way to import a file.
class QuranContentCard extends ConsumerWidget {
  const QuranContentCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = switch (ref.watch(quranLibraryProvider)) {
      QuranChecking() => '',
      QuranImporting() => 'جارٍ الاستيراد…',
      QuranMissing() => 'لم يُضف المصحف بعد',
      QuranReady(isComplete: true) => 'المصحف كامل مع التفسير الميسر',
      QuranReady(:final ayahs) => 'غير مكتمل: $ayahs آية',
    };
    return CalmLinkCard(
      icon: Icons.menu_book_outlined,
      title: 'محتوى المصحف والتفسير',
      subtitle: status.toArabicDigits(),
      onTap: () => showQuranImport(context),
    );
  }
}
