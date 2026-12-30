import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the reader asked for the whole screen. The shell hides its
/// navigation bar on the Quran tab while this is `true`.
final immersiveReadingProvider =
    NotifierProvider<ImmersiveReadingController, bool>(
      ImmersiveReadingController.new,
    );

class ImmersiveReadingController extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void leave() => state = false;
}
