// Enforces the layer rules in docs/architecture/overview.md#layers (C5) and
// the DateTime.now ban in docs/guides/date-and-time.md (C4).
//
// When a rule here changes, the overview's table changes in the same commit.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Platform plugin packages. Extend this list when a plugin is added.
const plugins = <String>[];

/// A layer rule: files under [path] may only import what [allows] accepts.
typedef LayerRule = ({String path, bool Function(String import) allows});

bool _startsWithAny(String import, List<String> prefixes) =>
    prefixes.any(import.startsWith);

bool _isPlugin(String import) =>
    plugins.any((p) => import.startsWith('package:$p/'));

final rules = <LayerRule>[
  (
    path: 'lib/utils/',
    allows: (i) => _startsWithAny(i, ['dart:', 'package:datebook/utils/']),
  ),
  (
    // The pure domain core. Use cases have their own rule below.
    path: 'lib/domain/',
    allows: (i) => _startsWithAny(i, [
      'dart:core',
      'dart:convert',
      'dart:collection',
      'package:meta/',
      'package:freezed_annotation/',
      'package:datebook/utils/',
      'package:datebook/domain/models/',
      'package:datebook/domain/dates/',
      'package:datebook/domain/reminders/',
      'package:datebook/domain/contract/',
    ]),
  ),
  (
    path: 'lib/domain/use_cases/',
    allows: (i) =>
        !_startsWithAny(i, [
          'package:flutter/',
          'package:material_ui/',
          'package:drift',
          'package:datebook/ui/',
          'package:datebook/routing/',
          'package:datebook/config/',
          'package:datebook/data/database/',
        ]) &&
        !_isPlugin(i) &&
        !(i.startsWith('package:datebook/data/services/') &&
            i.endsWith('_local.dart')),
  ),
  (
    path: 'lib/data/',
    allows: (i) => !_startsWithAny(i, [
      'package:datebook/ui/',
      'package:datebook/routing/',
      'package:datebook/config/',
    ]),
  ),
  (
    path: 'lib/ui/',
    allows: (i) =>
        !_startsWithAny(i, [
          'package:drift',
          'package:datebook/data/services/',
          'package:datebook/data/database/',
        ]) &&
        !_isPlugin(i),
  ),
];

/// The most specific rule for [path], or null if no rule applies.
LayerRule? ruleFor(String path) {
  LayerRule? best;
  for (final rule in rules) {
    if (path.startsWith(rule.path) &&
        (best == null || rule.path.length > best.path.length)) {
      best = rule;
    }
  }
  return best;
}

final _directive = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

/// Imports and exports in [source].
List<String> importsOf(String source) => [
  for (final line in source.split('\n'))
    if (_directive.firstMatch(line) case final match?) match.group(1)!,
];

/// `file: import` for each import in [source] that breaks [path]'s rule.
List<String> violations(String path, String source) {
  final rule = ruleFor(path);
  if (rule == null) return const [];
  return [
    for (final import in importsOf(source))
      if (!rule.allows(import)) '$path: $import',
  ];
}

bool _isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.startsWith('lib/l10n/generated/');

Map<String, String> _libSources() => {
  for (final entity in Directory('lib').listSync(recursive: true))
    if (entity is File &&
        entity.path.endsWith('.dart') &&
        !_isGenerated(entity.path.replaceAll(r'\', '/')))
      entity.path.replaceAll(r'\', '/'): entity.readAsStringSync(),
};

void main() {
  group('the rule checker', () {
    test('flags Flutter in the domain core', () {
      expect(
        violations(
          'lib/domain/dates/x.dart',
          "import 'package:flutter/foundation.dart';",
        ),
        ['lib/domain/dates/x.dart: package:flutter/foundation.dart'],
      );
    });

    test('flags the data layer in the domain core', () {
      expect(
        violations(
          'lib/domain/models/x.dart',
          "import 'package:datebook/data/database/app_database.dart';",
        ),
        hasLength(1),
      );
    });

    test('flags drift and services in the UI', () {
      expect(
        violations(
          'lib/ui/coming_up/x.dart',
          "import 'package:drift/drift.dart';\n"
              "import 'package:datebook/data/services/notifications/"
              "notification_service.dart';",
        ),
        hasLength(2),
      );
    });

    test('lets use cases import abstract repositories', () {
      expect(
        violations(
          'lib/domain/use_cases/x.dart',
          "import 'package:datebook/data/repositories/card/"
              "card_repository.dart';",
        ),
        isEmpty,
      );
    });

    test('flags the UI in the data layer', () {
      expect(
        violations(
          'lib/data/repositories/x.dart',
          "export 'package:datebook/ui/core/datebook_app.dart';",
        ),
        hasLength(1),
      );
    });
  });

  test('every file in lib/ follows the layer rules (C5)', () {
    final broken = [
      for (final MapEntry(key: path, value: source) in _libSources().entries)
        ...violations(path, source),
    ];

    expect(broken, isEmpty, reason: 'Imports that cross a layer:\n$broken');
  });

  test('only lib/utils/clock.dart reads DateTime.now() (C4)', () {
    final readers = [
      for (final MapEntry(key: path, value: source) in _libSources().entries)
        if (path != 'lib/utils/clock.dart' && source.contains('DateTime.now('))
          path,
    ];

    expect(readers, isEmpty, reason: 'Inject Clock instead in: $readers');
  });
}
