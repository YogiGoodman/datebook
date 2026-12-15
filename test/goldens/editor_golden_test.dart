@Tags(['golden'])
library;

import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/ui/card_editor/widgets/editor_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/harness.dart';

void main() {
  for (final MapEntry(key: name, value: variant) in goldenVariants.entries) {
    for (final (label, names) in [
      ('short', 'Mum'),
      ('long', 'Bartholomew Featherstonehaugh'),
    ]) {
      testWidgets('EditorHeader $label $name', (tester) async {
        await pumpComponent(
          tester,
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: EditorHeader(
                names: names,
                initials: names.substring(0, 1),
                color: CardColor.peach,
                lines: const ['Turns 61', 'Birthday · Tuesday · 15 December'],
                countdown: 'In 4 days',
                circle: 'Family',
                circleColor: CardColor.sage,
                onPhoto: () {},
                photoLabel: 'Choose a photo',
              ),
            ),
          ),
          size: const Size(390, 700),
          brightness: variant.brightness,
          textScale: variant.textScale,
        );
        await expectLater(
          find.byType(EditorHeader),
          matchesGoldenFile('editor/header_${label}_$name.png'),
        );
      });
    }
  }
}
