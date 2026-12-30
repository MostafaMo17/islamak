import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/features/settings/domain/privacy_policy.dart';

void main() {
  test('the published policy has the text of the app', () {
    final document = File('docs/PRIVACY_POLICY.md').readAsStringSync();
    for (final section in privacyPolicy) {
      expect(document, contains('## ${section.title}\n\n${section.body}\n'));
    }
  });
}
