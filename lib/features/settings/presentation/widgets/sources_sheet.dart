import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';

/// Credits that the licences of the content ask for.
Future<void> showSources(BuildContext context) => showAppBottomSheet<void>(
  context,
  title: 'المصادر والتراخيص',
  builder: (_) => const _Sources(),
);

class _Sources extends StatelessWidget {
  const _Sources();

  static const List<({String title, String detail, String link})> _sources = [
    (
      title: 'نص المصحف وخط الرسم العثماني',
      detail:
          'مجمع الملك فهد لطباعة المصحف الشريف، رواية حفص عن عاصم، الإصدار 3.0، '
          'بأسطر مصحف المدينة النبوية.',
      link: 'qurancomplex.gov.sa/quran-developer-platform',
    ),
    (
      title: 'التفسير الميسر',
      detail: 'مجمع الملك فهد لطباعة المصحف الشريف، الإصدار 3.0.',
      link: 'qurancomplex.gov.sa/quran-developer-platform',
    ),
    (
      title: 'بيانات السور والأحزاب، ومراجعة النص',
      detail: 'مشروع تنزيل، رخصة المشاع الإبداعي CC BY.',
      link: 'tanzil.net',
    ),
    (
      title: 'خط الواجهة IBM Plex Sans Arabic',
      detail: 'حقوق النشر 2019 لشركة IBM، رخصة SIL Open Font License 1.1.',
      link: 'openfontlicense.org',
    ),
    (
      title: 'التلاوات',
      detail:
          'المكتبة الصوتية للقرآن الكريم. لا تأتي مع التطبيق، بل تُسمع أو '
          'تُحمّل حين تطلبها.',
      link: 'mp3quran.net',
    ),
    (
      title: 'تفسير السعدي (اختياري)',
      detail:
          'من مكتبة QUL عبر مشروع tafsir_api. لا يأتي مع التطبيق، بل يُنزّل '
          'حين تطلبه، ولا يُغيّر فيه إلا شكل الأقواس.',
      link: 'github.com/spa5k/tafsir_api',
    ),
    (
      title: 'أذان الحرم المكي',
      detail:
          'أذان المغرب، ٢٥ فبراير ٢٠١٢. تصوير 3omar Faruq، رخصة CC BY 3.0. '
          'أُخذ الصوت وحده وقُصّ أوله وآخره.',
      link: 'commons.wikimedia.org',
    ),
    (
      title: 'أذان عاقب عزيز',
      detail: 'ملكية عامة CC0، من ويكيميديا كومنز.',
      link: 'commons.wikimedia.org',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final source in _sources)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(source.title, style: theme.textTheme.titleSmall),
              Text(source.detail, style: theme.textTheme.bodySmall),
              Text(
                source.link,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        OutlinedButton(
          onPressed: () => showLicensePage(
            context: context,
            useRootNavigator: true,
            applicationName: AppConstants.appName,
            applicationVersion: AppConstants.appVersion,
          ),
          child: const Text('تراخيص البرمجيات'),
        ),
      ],
    );
  }
}
