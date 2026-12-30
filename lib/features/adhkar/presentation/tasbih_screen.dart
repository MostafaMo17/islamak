import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/application/tasbih_controller.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/presentation/widgets/tasbih_phrases_sheet.dart';
import 'package:sakina/features/adhkar/presentation/widgets/tasbih_ring.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// Full-screen counter. The whole middle of the screen is the button.
class TasbihScreen extends ConsumerWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasbih = ref.watch(tasbihControllerProvider);
    final session = tasbih.value?.active;
    final haptics = ref.watch(tasbihHapticsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('المسبحة'),
        actions: [
          IconButton(
            tooltip: haptics ? 'إيقاف الاهتزاز' : 'تشغيل الاهتزاز',
            icon: Icon(haptics ? Icons.vibration : Icons.mobile_off_outlined),
            onPressed: () => ref.read(tasbihHapticsProvider.notifier).toggle(),
          ),
          IconButton(
            tooltip: 'تصفير العداد',
            icon: const Icon(Icons.replay_outlined),
            onPressed: session == null || session.count == 0
                ? null
                : () => _confirmReset(context, ref, session),
          ),
        ],
      ),
      body: SafeArea(
        child: session != null
            ? _Counter(session: session)
            : tasbih.hasError
            ? Center(
                child: AppStateView(
                  icon: Icons.error_outline,
                  title: 'تعذّر فتح المسبحة',
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => ref.invalidate(tasbihControllerProvider),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    WidgetRef ref,
    TasbihSession session,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'تصفير العداد؟',
      message:
          'يعود عدّ «${session.label}» إلى الصفر، ويبقى مجموعه الكلي محفوظًا.',
      confirmLabel: 'تصفير',
    );
    if (confirmed) {
      await ref.read(tasbihControllerProvider.notifier).reset();
    }
  }
}

class _Counter extends ConsumerWidget {
  const _Counter({required this.session});

  static const List<int> _targets = [33, 99, 0];

  final TasbihSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(tasbihControllerProvider.notifier);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: TextButton.icon(
            onPressed: () => showTasbihPhrases(context),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.expand_more),
            label: Text(
              session.label,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            button: true,
            label: 'سبّح',
            value: '${session.count}'.toArabicDigits(),
            onTap: controller.increment,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: controller.increment,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const SubtleGeometricBackdrop(),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: TasbihRing(session: session),
                      ),
                    ),
                  ),
                  if (session.count == 0)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          'اضغط في أي مكان للعدّ',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (final target in _targets)
              ButtonSegment(
                value: target,
                label: Text(target == 0 ? 'مفتوح' : '$target'.toArabicDigits()),
              ),
          ],
          selected: {session.target},
          onSelectionChanged: (selection) =>
              controller.setTarget(selection.single),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            'المجموع الكلي: ${session.lifetimeCount}'.toArabicDigits(),
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
