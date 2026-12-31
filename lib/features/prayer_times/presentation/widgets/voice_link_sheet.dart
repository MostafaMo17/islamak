import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/domain/adhan_voice_status.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';

/// Asks for a direct link to a recording. `null` when it is closed.
Future<Uri?> showVoiceLinkSheet(BuildContext context, Muadhin voice) =>
    showAppBottomSheet<Uri>(
      context,
      title: voice.labelAr,
      builder: (_) => const _LinkForm(),
    );

class _LinkForm extends StatefulWidget {
  const _LinkForm();

  @override
  State<_LinkForm> createState() => _LinkFormState();
}

class _LinkFormState extends State<_LinkForm> {
  final TextEditingController _input = TextEditingController();
  bool _isInvalid = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final link = parseVoiceLink(_input.text);
    if (link == null) {
      setState(() => _isInvalid = true);
    } else {
      Navigator.pop(context, link);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(
          'لم نجد لهذا الصوت تسجيلًا يسمح صاحبه بنشره. إن كان عندك رابط مباشر '
          'لملف MP3 يحق لك استخدامه، فألصقه هنا.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        TextField(
          controller: _input,
          autofocus: true,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            hintText: 'https://…/adhan.mp3',
            hintTextDirection: TextDirection.ltr,
            errorText: _isInvalid ? 'يجب أن يبدأ الرابط بـ https://' : null,
          ),
          onSubmitted: (_) => _submit(),
        ),
        FilledButton(onPressed: _submit, child: const Text('حفظ الرابط')),
      ],
    );
  }
}
