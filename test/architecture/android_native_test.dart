import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Catches the mistakes in the Android files that would otherwise only show up
/// in a Gradle build, which needs the Android SDK.
void main() {
  const main = 'android/app/src/main';
  final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
  final kotlin = {
    for (final file in Directory('$main/kotlin').listSync(recursive: true))
      if (file is File)
        file.path.replaceAll(r'\', '/').substring('$main/kotlin/'.length): file
            .readAsStringSync(),
  };

  Set<String> resources(String type) => {
    for (final directory in Directory('$main/res').listSync())
      if (directory is Directory &&
          directory.uri.pathSegments
                  .lastWhere((s) => s.isNotEmpty)
                  .split('-')
                  .first ==
              type)
        for (final file in directory.listSync())
          file.uri.pathSegments.last.split('.').first,
  };

  test('packages follow the folders', () {
    expect(kotlin, isNotEmpty);
    for (final MapEntry(key: path, value: source) in kotlin.entries) {
      final folder = path.substring(0, path.lastIndexOf('/'));
      expect(source, startsWith('package ${folder.replaceAll('/', '.')}\n'));
    }
  });

  test('every component exists and says whether it is exported', () {
    final components = RegExp(
      r'<(?:activity|service|receiver|provider)\s[^>]*>',
    ).allMatches(manifest).map((match) => match[0]!).toList();
    expect(components.length, greaterThan(4));
    for (final component in components) {
      expect(component, contains('android:exported="'));
      final name = RegExp(r'android:name="\.([\w.]+)"').firstMatch(component);
      if (name == null) continue;
      final path = 'com/islamak/app/${name[1]!.replaceAll('.', '/')}.kt';
      expect(kotlin.keys, contains(path));
    }
  });

  test('a restart arms both the adhan and the quiet reminders again', () {
    final receiver = kotlin['com/islamak/app/adhan/AdhanBootReceiver.kt']!;
    expect(receiver, contains('AdhanAlarmScheduler.rescheduleAllFromPrefs('));
    expect(receiver, contains('QuietReminders.arm('));
    expect(manifest, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
    expect(manifest, contains('android.intent.action.BOOT_COMPLETED'));
  });

  test('every layout, drawable and xml resource exists', () {
    for (final type in ['layout', 'drawable', 'xml']) {
      final existing = resources(type);
      final used = {
        for (final source in kotlin.values)
          for (final match in RegExp(
            '(?<!android\\.)R\\.$type\\.(\\w+)',
          ).allMatches(source))
            match[1]!,
        for (final match in RegExp('"@$type/(\\w+)"').allMatches(manifest))
          match[1]!,
      };
      expect(existing, containsAll(used), reason: type);
    }
  });

  test('pending intents are immutable', () {
    for (final MapEntry(key: path, value: source) in kotlin.entries) {
      if (!source.contains('PendingIntent.get')) continue;
      expect(source, contains('FLAG_IMMUTABLE'), reason: path);
      expect(source, isNot(contains('FLAG_MUTABLE')), reason: path);
    }
  });

  test('sounds loaded by name survive the release build', () {
    expect(
      File('$main/res/raw/keep.xml').readAsStringSync(),
      contains('tools:keep="@raw/adhan_*,@raw/pre_adhan_reminder"'),
    );
  });

  test('every bundled sound is a real, small MP3 with an allowed name', () {
    final sounds = [
      for (final file in Directory('$main/res/raw').listSync())
        if (file is File && !file.path.endsWith('keep.xml')) file,
    ];
    expect(sounds, isNotEmpty);
    final sources = File('assets/AUDIO_SOURCES.md').readAsLinesSync();
    for (final sound in sounds) {
      // This repository is public: nothing without a source and a licence.
      final row = sources.where(
        (line) => line.startsWith('| `${sound.uri.pathSegments.last}` |'),
      );
      expect(row, hasLength(1), reason: sound.path);
      expect(row.single.split('|').skip(2).take(2), everyElement(isNot(' ')));
      expect(sound.uri.pathSegments.last, matches(r'^[a-z][a-z0-9_]*\.mp3$'));
      final bytes = sound.readAsBytesSync();
      expect(bytes.length, inInclusiveRange(5000, 1500 * 1024));
      final hasTag = String.fromCharCodes(bytes.take(3)) == 'ID3';
      final isFrame = bytes[0] == 0xFF && bytes[1] & 0xE0 == 0xE0;
      expect(hasTag || isFrame, isTrue, reason: sound.path);
    }
  });

  test('the launch is lapis in every mode and version of Android', () {
    final styles = [
      for (final file in Directory('$main/res').listSync(recursive: true))
        if (file is File && file.path.endsWith('styles.xml')) file,
    ];
    // One for Android 12 and later, and none for dark mode, which would win.
    expect(styles, hasLength(2));
    for (final file in styles) {
      final xml = file.readAsStringSync();
      expect(xml, isNot(matches('color/white|colorBackground|Theme.Light')));
      expect(xml, contains('name="LaunchTheme"'));
    }
    final splash = File('$main/res/values-v31/styles.xml').readAsStringSync();
    expect(splash, contains('windowSplashScreenBackground">@color/lapis<'));
    expect(
      File('$main/res/values/colors.xml').readAsStringSync(),
      contains('name="lapis">#163244<'),
    );
  });

  test('no signing key can be committed, and CI knows the secrets', () {
    final ignored = File('.gitignore').readAsStringSync();
    for (final pattern in ['*.jks', '*.keystore', '/android/key.properties']) {
      expect(ignored, contains('\n$pattern\n'));
    }
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final workflow = File('.github/workflows/build_android_apk.yml')
        .readAsStringSync();
    for (final name in ['KEYSTORE_PASSWORD', 'KEY_ALIAS', 'KEY_PASSWORD']) {
      expect(gradle, contains('"$name"'));
      expect(workflow, contains('secrets.$name }}'));
    }
    expect(workflow, contains('KEYSTORE_FILE='));
    expect(gradle, contains('"KEYSTORE_FILE"'));
  });
}
