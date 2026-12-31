import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the import rules of ARCHITECTURE.md.
final RegExp _directive = RegExp(
  r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
final RegExp _feature = RegExp(r'^features/([^/]+)/(.+)$');

const _networking = ['http', 'dio', 'firebase_core', 'web_socket_channel'];
const _notInDomain = [
  'package:flutter/',
  'package:flutter_riverpod/',
  'package:material_ui/',
  'package:drift/',
];

/// [path] is relative to `lib/`, with forward slashes.
List<String> findViolations(String path, String source) {
  final own = _feature.firstMatch(path);
  final ownFeature = own?[1];
  final isDomain = own?[2]!.startsWith('domain/') ?? false;
  final violations = <String>[];

  for (final match in _directive.allMatches(source)) {
    final uri = match[1]!;
    void report(String rule) => violations.add('$path -> $uri: $rule');

    if (uri.startsWith('../')) report('use a package import');
    if (_networking.any((name) => uri.startsWith('package:$name/'))) {
      report('use DownloadService');
    }
    if (uri == 'package:flutter/material.dart' ||
        uri == 'package:flutter/cupertino.dart') {
      report('import material_ui instead');
    }
    if (isDomain && _notInDomain.any(uri.startsWith)) {
      report('domain/ is plain Dart');
    }

    if (!uri.startsWith('package:sakina/')) continue;
    final target = _feature.firstMatch(uri.substring('package:sakina/'.length));
    if (target == null) {
      final isPlainCore =
          uri.startsWith('package:sakina/core/constants/') ||
          uri.startsWith('package:sakina/core/error/');
      if (isDomain && !isPlainCore) report('domain/ is plain Dart');
      continue;
    }

    final targetFeature = target[1]!;
    final targetFile = target[2]!;
    if (ownFeature == targetFeature) {
      if (isDomain && !targetFile.startsWith('domain/')) {
        report('domain/ depends on nothing else in its feature');
      }
      continue;
    }
    if (path.startsWith('shared/') ||
        (path.startsWith('core/') && !path.startsWith('core/router/'))) {
      report('core/ and shared/ do not know features');
    }
    if (isDomain) report('domain/ does not know other features');
    if (targetFile != '$targetFeature.dart') report('use the feature barrel');
  }
  return violations;
}

void main() {
  test('lib/ respects the import boundaries', () {
    final root = Directory('lib');
    final files = root
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
        .toList();
    expect(files.length, greaterThan(50));

    final violations = [
      for (final file in files)
        ...findViolations(
          file.path.replaceAll(r'\', '/').substring('lib/'.length),
          file.readAsStringSync(),
        ),
    ];
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('only the download service opens connections', () {
    final users = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            RegExp(r'\bHttpClient\b').hasMatch(file.readAsStringSync()))
          file.uri.pathSegments.last,
    ];
    expect(users, ['download_service.dart']);
  });

  test('every feature has a barrel', () {
    for (final directory in Directory('lib/features').listSync()) {
      final name = directory.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      expect(
        File('lib/features/$name/$name.dart').existsSync(),
        isTrue,
        reason: name,
      );
    }
  });

  group('findViolations', () {
    void expectRule(String path, String uri, {required bool allowed}) {
      final found = findViolations(path, "import '$uri';\n");
      expect(found, allowed ? isEmpty : isNotEmpty, reason: '$path -> $uri');
    }

    const quran = 'package:sakina/features/quran';

    test('allows barrels and blocks internals between features', () {
      const home = 'features/home/presentation/home_screen.dart';
      expectRule(home, '$quran/quran.dart', allowed: true);
      expectRule(
        home,
        '$quran/data/drift_quran_repository.dart',
        allowed: false,
      );
      expectRule(home, '$quran/presentation/quran_screen.dart', allowed: false);
    });

    test('keeps core and shared free of features, except the router', () {
      expectRule(
        'core/router/app_router.dart',
        '$quran/quran.dart',
        allowed: true,
      );
      expectRule(
        'core/theme/app_theme.dart',
        '$quran/quran.dart',
        allowed: false,
      );
      expectRule('shared/widgets/x.dart', '$quran/quran.dart', allowed: false);
    });

    test('keeps domain plain', () {
      const domain = 'features/quran/domain/x.dart';
      expectRule(domain, '$quran/domain/quran_models.dart', allowed: true);
      expectRule(domain, 'package:drift/drift.dart', allowed: false);
      expectRule(
        domain,
        '$quran/data/drift_quran_repository.dart',
        allowed: false,
      );
      expectRule(domain, 'package:sakina/core/storage/x.dart', allowed: false);
    });

    test('blocks networking and the old Material library', () {
      expectRule('app.dart', 'package:dio/dio.dart', allowed: false);
      expectRule('app.dart', 'package:flutter/material.dart', allowed: false);
    });
  });
}
