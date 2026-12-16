import 'package:datebook/domain/models/card_color.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/circle_card.dart';
import 'package:datebook/ui/core/ui/circle_view.dart';
import 'package:datebook/ui/core/ui/face_folder.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/harness.dart';

CircleView circle({int count = 6}) => CircleView(
  id: 'family',
  name: 'Family',
  color: CardColor.sage,
  count: count,
  faces: [
    for (final name in ['Ann', 'Ben', 'Cal', 'Dee', 'Eve', 'Fay'].take(count))
      CircleFace(initials: name[0], color: CardColor.peach),
  ],
);

Widget card(CircleView view) => Center(
  child: SizedBox(width: 334, height: 520, child: CircleCard(circle: view)),
);

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets(
      'FR-001 a folder of up to four faces, the group icon and the count on '
      '${platform.name}',
      (tester) async {
        await pumpComponent(tester, card(circle()), platform: platform);

        expect(find.text('Circle · 6 people'), findsOneWidget);
        expect(find.text('Family'), findsOneWidget);
        expect(
          find.byIcon(
            platform == TargetPlatform.iOS
                ? circleIcon.ios
                : circleIcon.android,
          ),
          findsOneWidget,
        );
        final faces = find.descendant(
          of: find.byType(FaceFolder),
          matching: find.byType(FaceSphere),
        );
        expect(faces, findsNWidgets(AppSizes.folderFaces));
        // Never one large sphere: every face is under half the folder.
        final folder = tester.getSize(find.byType(FaceFolder)).width;
        for (final face in tester.widgetList<FaceSphere>(faces)) {
          expect(face.size, lessThan(folder / 2));
        }
        expect(find.byType(FaceSphere), findsNWidgets(AppSizes.folderFaces));
      },
    );
  }

  testWidgets('one person reads "1 person"', (tester) async {
    await pumpComponent(tester, card(circle(count: 1)));

    expect(find.text('Circle · 1 person'), findsOneWidget);
    expect(find.byType(FaceSphere), findsOneWidget);
  });

  testWidgets('fits at 200% text', (tester) async {
    await pumpComponent(tester, card(circle()), textScale: 2);

    expect(tester.takeException(), isNull);
  });
}
