import 'package:datebook/routing/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('S5.1 month reads as a year and month', () {
    expect(
      ComingUpFocus.parse({'month': '2027-01'}),
      const FocusMonth(2027, 1),
    );
  });

  test('S5.2 card reads as an occasion id', () {
    expect(ComingUpFocus.parse({'card': 'abc'}), const FocusCard('abc'));
  });

  test('card wins over month', () {
    expect(
      ComingUpFocus.parse({'card': 'abc', 'month': '2027-01'}),
      const FocusCard('abc'),
    );
  });

  test('nothing, or a malformed month, means no focus', () {
    expect(ComingUpFocus.parse({}), isNull);
    expect(ComingUpFocus.parse({'month': '2027-13'}), isNull);
    expect(ComingUpFocus.parse({'month': 'January'}), isNull);
    expect(ComingUpFocus.parse({'card': ''}), isNull);
  });

  test('FR-001 a card\'s detail path, safe for any id', () {
    expect(Routes.card('abc'), '/card/abc');
    expect(Routes.card('a/b c'), '/card/a%2Fb%20c');
  });

  test('Coming up at a card round-trips through parse', () {
    final uri = Uri.parse(Routes.comingUpAt('abc'));

    expect(uri.path, Routes.comingUp);
    expect(ComingUpFocus.parse(uri.queryParameters), const FocusCard('abc'));
  });

  test('spec 007 FR-001 the editor paths, with an optional circle', () {
    expect(Routes.newCard(), '/card/new');
    expect(Routes.newCard(circleId: 'c 1'), '/card/new?circleId=c+1');
    expect(Routes.editCard('abc'), '/card/abc/edit');
    expect(Routes.editCard('a/b'), '/card/a%2Fb/edit');
  });
}
