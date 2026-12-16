import 'package:datebook/ui/circles/widgets/circle_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/builders/builders.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../circles_harness.dart';

void main() {
  late FakeLibrary library;

  setUp(() {
    library = FakeLibrary();
    addCard(library, 'Ann', month: 1, day: 5);
    library
      ..circles['family'] = aCircle(id: 'family')
      ..circleMembers['family'] = ['Ann'];
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    group('on ${platform.name}', () {
      testWidgets('D109 the circle mark opens its circle', (tester) async {
        await pumpHome(tester, library, platform: platform);

        await tester.tap(find.text('Family').hitTestable());
        await tester.pumpAndSettle();

        expect(find.byType(CircleScreen), findsOneWidget);
      });

      testWidgets('D109 with two circles, the mark asks which', (tester) async {
        library
          ..circles['work'] = aCircle(id: 'work', name: 'Work', position: 1)
          ..circleMembers['work'] = ['Ann'];
        await pumpHome(tester, library, platform: platform);

        await tester.tap(find.text('Family +1').hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('Open circle'), findsOneWidget);
        await tester.tap(find.text('Work').last);
        await tester.pumpAndSettle();

        expect(find.byType(CircleScreen), findsOneWidget);
        expect(find.text('Work'), findsWidgets);
      });
    });
  }
}
