import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/services/haptics_service.dart';

/// Copies [text], with a light tap and a short message.
Future<void> copyText(BuildContext context, WidgetRef ref, String text) async {
  unawaited(ref.read(hapticsServiceProvider).light());
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(const SnackBar(content: Text('تم النسخ')));
}
