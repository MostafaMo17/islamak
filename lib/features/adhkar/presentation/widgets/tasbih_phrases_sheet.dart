import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/application/tasbih_controller.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';

Future<void> showTasbihPhrases(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      title: 'اختر الذكر',
      builder: (_) => const _Phrases(),
    );

class _Phrases extends ConsumerStatefulWidget {
  const _Phrases();

  @override
  ConsumerState<_Phrases> createState() => _PhrasesState();
}

class _PhrasesState extends ConsumerState<_Phrases> {
  final TextEditingController _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _select(int id) async {
    await ref.read(tasbihControllerProvider.notifier).select(id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _add() async {
    if (_input.text.trim().isEmpty) return;
    await ref.read(tasbihControllerProvider.notifier).addPhrase(_input.text);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete(TasbihSession session) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'حذف الذكر؟',
      message: 'يُحذف «${session.label}» مع عدّه ومجموعه الكلي.',
      confirmLabel: 'حذف',
    );
    if (confirmed && mounted) {
      await ref
          .read(tasbihControllerProvider.notifier)
          .deletePhrase(session.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasbihControllerProvider).value;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final session in state?.sessions ?? const <TasbihSession>[])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(session.label),
            subtitle: Text(
              'المجموع: ${session.lifetimeCount}'.toArabicDigits(),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (session.isCustom)
                  IconButton(
                    tooltip: 'حذف ${session.label}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(session),
                  ),
                if (session.id == state?.activeId)
                  Icon(Icons.check, color: scheme.primary),
              ],
            ),
            onTap: () => _select(session.id),
          ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _input,
          maxLength: 80,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            hintText: 'أضف ذكرًا آخر',
            counterText: '',
            suffixIcon: IconButton(
              tooltip: 'إضافة',
              icon: const Icon(Icons.add),
              onPressed: _add,
            ),
          ),
        ),
      ],
    );
  }
}
