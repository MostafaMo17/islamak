import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_constants.dart';

/// The name and id of the app are repeated in files that Dart cannot reach.
void main() {
  String read(String path) => File(path).readAsStringSync();

  test('Android shows the same name as the app', () {
    expect(
      read('android/app/src/main/AndroidManifest.xml'),
      contains('android:label="${AppConstants.appName}"'),
    );
  });

  test('id, namespace and main activity belong together', () {
    const id = 'com.islamak.app';
    final gradle = read('android/app/build.gradle.kts');
    expect(gradle, contains('applicationId = "$id"'));
    expect(gradle, contains('namespace = "$id"'));
    final activity = read(
      'android/app/src/main/kotlin/${id.replaceAll('.', '/')}/MainActivity.kt',
    );
    expect(activity, startsWith('package $id'));
  });

  test('every launcher icon resource exists', () {
    const resources = 'android/app/src/main/res';
    for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      for (final path in [
        'mipmap-$density/ic_launcher.png',
        'drawable-$density/ic_launcher_foreground.png',
      ]) {
        expect(File('$resources/$path').existsSync(), isTrue, reason: path);
      }
    }
    expect(
      read('$resources/values/colors.xml'),
      contains('name="ic_launcher_background"'),
    );
  });
}
