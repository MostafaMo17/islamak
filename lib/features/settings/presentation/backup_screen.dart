import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/backup_service_contract.dart';
import 'package:sakina/core/services/json_backup_service.dart';
import 'package:sakina/core/services/share_service.dart';
import 'package:sakina/core/services/text_file_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/core/utils/date_key.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/copy_text.dart';
import 'package:sakina/shared/widgets/section_header.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: 'النسخ الاحتياطي',
      children: [
        Text(
          'تشمل النسخة إعداداتك وعلاماتك ومفضلتك وتقدّمك في الأذكار والتسبيح '
          'والختمة ومتابعة العبادة، دون الملفات التي نزّلتها. لا تُرسل إلى أي '
          'مكان إلا إذا شاركتها أنت.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SectionHeader('حفظ نسخة'),
        CalmLinkCard(
          icon: Icons.copy_outlined,
          title: 'نسخ النسخة الاحتياطية',
          subtitle: 'كنص تلصقه في أي مكان آمن',
          onTap: () async {
            final json = await ref.read(backupServiceProvider).exportJson();
            if (context.mounted) await copyText(context, ref, json);
          },
        ),
        CalmLinkCard(
          icon: Icons.ios_share_outlined,
          title: 'مشاركة كملف',
          onTap: () => _shareFile(context, ref),
        ),
        const SectionHeader('استعادة نسخة'),
        CalmLinkCard(
          icon: Icons.content_paste_outlined,
          title: 'استعادة من نص',
          onTap: () async {
            final json = await showAppBottomSheet<String>(
              context,
              title: 'استعادة من نص',
              builder: (_) => const _PasteForm(),
            );
            if (json != null && context.mounted) {
              await _restore(context, ref, json);
            }
          },
        ),
        CalmLinkCard(
          icon: Icons.folder_open_outlined,
          title: 'استعادة من ملف',
          onTap: () async {
            final file = await ref.read(textFileServiceProvider).openJson();
            if (!context.mounted) return;
            switch (file) {
              case Ok(value: final json?):
                await _restore(context, ref, json);
              case Ok():
                break;
              case Err():
                _show(context, 'تعذّر فتح الملف.');
            }
          },
        ),
      ],
    );
  }

  Future<void> _shareFile(BuildContext context, WidgetRef ref) async {
    final json = await ref.read(backupServiceProvider).exportJson();
    final date = dateKeyOf(ref.read(clockProvider)());
    final result = await ref
        .read(shareServiceProvider)
        .shareJson(
          json,
          fileName:
              '${AppConstants.appNameLatin.toLowerCase()}-backup-$date.json',
        );
    if (!result.isOk && context.mounted) {
      _show(context, 'تعذّرت المشاركة. يمكنك نسخ النسخة كنص.');
    }
  }

  /// Shows what is inside, and replaces the data only after a confirmation.
  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    String json,
  ) async {
    final service = ref.read(backupServiceProvider);
    final BackupSummary summary;
    switch (service.inspect(json)) {
      case Err():
        _show(context, 'هذه ليست نسخة احتياطية صالحة. لم يتغير شيء.');
        return;
      case Ok(:final value):
        summary = value;
    }
    final date = summary.createdAt.toLocal();
    final confirmed = await showConfirmDialog(
      context,
      title: 'استعادة هذه النسخة؟',
      message:
          'نسخة ${date.day}/${date.month}/${date.year}:\n'
                  '• العلامات المرجعية: ${summary.bookmarks}\n'
                  '• أيام الأذكار: ${summary.adhkarDays}\n'
                  '• أذكار المسبحة: ${summary.tasbihPhrases}\n'
                  '• المفضلة: ${summary.favorites}\n'
                  '• الختمات: ${summary.khatmahs}\n'
                  '• أيام متابعة العبادة: ${summary.trackedDays}\n\n'
                  'ستحل محل بياناتك وإعداداتك الحالية.'
              .toArabicDigits(),
      confirmLabel: 'استعادة',
    );
    if (!confirmed) return;
    final result = await service.restore(json);
    if (context.mounted) {
      _show(
        context,
        result.isOk
            ? 'تمت استعادة بياناتك.'
            : 'تعذّرت الاستعادة. بياناتك الحالية كما هي.',
      );
    }
  }

  static void _show(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(message)));
}

class _PasteForm extends StatefulWidget {
  const _PasteForm();

  @override
  State<_PasteForm> createState() => _PasteFormState();
}

class _PasteFormState extends State<_PasteForm> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (mounted && data?.text != null) _text.text = data!.text!;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        TextField(
          controller: _text,
          minLines: 5,
          maxLines: 8,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'الصق نص النسخة هنا'),
        ),
        OutlinedButton(onPressed: _paste, child: const Text('لصق من الحافظة')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _text.text),
          child: const Text('معاينة'),
        ),
      ],
    );
  }
}
