import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/prayer_times.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// Muadhin, and how to stop a phone from silencing the adhan to save battery.
class BatteryGuideScreen extends ConsumerWidget {
  const BatteryGuideScreen({super.key});

  // Menu names move between versions, so the steps stay general.
  static const Map<String, List<String>> _guides = {
    'أندرويد ١٢ وما بعده': [
      'افتح إعدادات الهاتف، ثم التطبيقات، ثم اختر التطبيق.',
      'اسمح بالإشعارات.',
      'اسمح بالمنبهات والتذكيرات، ليرن الأذان في دقيقته.',
      'في أندرويد ١٤ وما بعده، اسمح بإشعارات ملء الشاشة.',
      'اجعل استخدام البطارية «غير مقيّد».',
    ],
    'سامسونج': [
      'الإعدادات، ثم البطارية، ثم حدود الاستخدام في الخلفية.',
      'أضف التطبيق إلى «التطبيقات التي لا تدخل وضع السكون أبدًا».',
    ],
    'شاومي (MIUI وHyperOS)': [
      'من معلومات التطبيق، فعّل «التشغيل التلقائي».',
      'اجعل موفر البطارية للتطبيق «بلا قيود».',
      'من التطبيقات الأخيرة، اضغط مطولًا على التطبيق وثبّته بالقفل.',
    ],
    'أوبو وريلمي': [
      'من معلومات التطبيق، اسمح بالتشغيل التلقائي.',
      'من استخدام البطارية، اسمح بالنشاط في الخلفية.',
    ],
    'فيفو': [
      'الإعدادات، ثم البطارية، ثم استهلاك الطاقة في الخلفية.',
      'اسمح للتطبيق بالعمل في الخلفية، وفعّل التشغيل التلقائي.',
    ],
    'هواوي': [
      'الإعدادات، ثم البطارية، ثم تشغيل التطبيقات.',
      'أوقف الإدارة التلقائية للتطبيق، واسمح بالخيارات الثلاثة.',
    ],
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AppPage(
      title: 'الأذان والبطارية',
      children: [
        const SectionHeader('صوت المؤذن'),
        const CalmCard(padding: EdgeInsets.zero, child: AdhanPreferencesForm()),
        const SectionHeader('ليصلك الأذان في وقته'),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Text(
                'توقف بعض الهواتف التطبيقات في الخلفية لتوفير البطارية، فيتأخر '
                'الأذان. استثناء التطبيق يحل ذلك غالبًا.',
                style: theme.textTheme.bodyMedium,
              ),
              FilledButton.tonal(
                onPressed: () => _requestExemption(context, ref),
                child: const Text('استثناء التطبيق من توفير البطارية'),
              ),
            ],
          ),
        ),
        const SectionHeader('خطوات حسب نوع الهاتف'),
        for (final MapEntry(key: phone, value: steps) in _guides.entries)
          CalmCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              shape: const Border(),
              title: Text(phone, style: theme.textTheme.titleMedium),
              childrenPadding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final step in steps) Text('• $step')],
            ),
          ),
        Text(
          'قد تختلف أسماء القوائم حسب إصدار الهاتف.',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _requestExemption(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(adhanSchedulerServiceProvider)
        .requestBatteryExemption();
    if (!context.mounted) return;
    final message = switch (result) {
      Ok(value: true) => 'التطبيق مستثنى من توفير البطارية.',
      Ok(value: false) => 'لم يُستثنَ التطبيق. يمكنك المحاولة مرة أخرى.',
      Err(failure: AppFailure(kind: AppFailureKind.unsupported)) =>
        'هذا الزر غير متاح في هذه النسخة. اتبع الخطوات أدناه.',
      Err() => 'تعذّر فتح الإعداد. اتبع الخطوات أدناه.',
    };
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
