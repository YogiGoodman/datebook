import 'dart:io';

import 'package:datebook/config/licences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SC-003 Open-source licences shows the Fluent Emoji notice word for '
      'word', () async {
    registerLicences();

    final entries = await LicenseRegistry.licenses.toList();
    final fluent = entries.where((e) => e.packages.contains('Fluent Emoji'));
    expect(fluent, hasLength(1));
    final text = fluent.single.paragraphs.map((p) => p.text).join(' ');
    expect(text, contains('Copyright (c) Microsoft Corporation.'));
    expect(text, contains('MIT License'));
  });

  test('FR-009 the bundled notice is the one kept with the sources', () {
    expect(
      File(fluentEmojiLicence).readAsStringSync(),
      File('tool/avatars/fluent/LICENSE').readAsStringSync(),
    );
  });
}
