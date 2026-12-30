import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/services/share_service.dart';

/// Opens the share sheet with a short message about the app and its dedication.
Future<void> shareApp(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref
      .read(shareServiceProvider)
      .shareText(AppConstants.appShareMessage);
  if (result.isOk) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(const SnackBar(content: Text('تعذّر فتح المشاركة.')));
}

class ShareAppButton extends ConsumerWidget {
  const ShareAppButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FilledButton.icon(
      onPressed: () => shareApp(context, ref),
      icon: const Icon(Icons.ios_share_outlined, size: 18),
      label: const Text('شارك التطبيق كصدقة جارية'),
    );
  }
}
