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

  test('every layout, drawable and xml resource exists', () {
    for (final type in ['layout', 'drawable', 'xml']) {
      final existing = resources(type);
      final used = {
        for (final source in kotlin.values)
          for (final match in RegExp('R\\.$type\\.(\\w+)').allMatches(source))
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
    for (final sound in sounds) {
      expect(sound.uri.pathSegments.last, matches(r'^[a-z][a-z0-9_]*\.mp3$'));
      final bytes = sound.readAsBytesSync();
      expect(bytes.length, inInclusiveRange(5000, 1500 * 1024));
      final hasTag = String.fromCharCodes(bytes.take(3)) == 'ID3';
      final isFrame = bytes[0] == 0xFF && bytes[1] & 0xE0 == 0xE0;
      expect(hasTag || isFrame, isTrue, reason: sound.path);
    }
  });
}
