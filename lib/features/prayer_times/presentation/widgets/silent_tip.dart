import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';

/// How to keep the phone quiet during the prayer. The app does not switch the
/// sound off by itself: that would need a permission over the whole phone.
class SilentTipCard extends StatelessWidget {
  const SilentTipCard({super.key});

  @override
  Widget build(BuildContext context) => CalmLinkCard(
    icon: Icons.do_not_disturb_on_outlined,
    title: 'نصيحة: صامت وقت الصلاة',
    subtitle: 'كيف تُسكت هاتفك بلمسة، أو تلقائيًا',
    onTap: () => showAppBottomSheet<void>(
      context,
      title: 'صامت وقت الصلاة',
      builder: (_) => const _Steps(),
    ),
  );
}

class _Steps extends StatelessWidget {
  const _Steps();

  static const List<({String title, String text})> _ways = [
    (
      title: 'بلمسة واحدة',
      text:
          'اسحب شريط الإشعارات لأسفل، واضغط «عدم الإزعاج». اضغط مطولًا عليه '
          'لتختار مدة، مثل ساعة، فيعود الصوت وحده بعدها.',
    ),
    (
      title: 'تلقائيًا كل يوم',
      text:
          'من إعدادات الهاتف، افتح «عدم الإزعاج» ثم «الجداول»، وأضف جدولًا لوقت '
          'الصلاة في المسجد، مثل ظهر الجمعة.',
    ),
    (
      title: 'ليبقى الأذان مسموعًا',
      text:
          'الأذان منبّه، فاسمح بـ «المنبهات» في إعدادات «عدم الإزعاج». إن أردت '
          'أن يصمت مع هاتفك، ففعّل «احترام الوضع الصامت» في إعدادات الأذان.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final (index, way) in _ways.indexed)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${index + 1}. ${way.title}'.toArabicDigits(),
                style: text.titleSmall,
              ),
              Text(way.text, style: text.bodyMedium),
            ],
          ),
        Text('قد تختلف الأسماء قليلًا من هاتف إلى آخر.', style: text.bodySmall),
      ],
    );
  }
}
