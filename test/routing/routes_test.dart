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
}
