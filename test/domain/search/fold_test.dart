import 'package:datebook/domain/search/fold.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FR-002 case and accents fold away', () {
    expect(fold('Zoë'), 'zoe');
    expect(fold('PRÌYA'), 'priya');
    expect(fold('Łukasz'), 'łukasz');
    expect(fold('Renée Ångström'), 'renee angstrom');
  });

  test('FR-002 Turkish ı and İ fold to i', () {
    expect(fold('Işıl'), 'isil');
    expect(fold('İpek'), 'ipek');
  });

  test('FR-002 scripts without case are kept', () {
    expect(fold('美咲'), '美咲');
    expect(fold('प्रिया'), 'प्रिया');
    expect(fold('Ελένη'), 'ελενη');
  });
}
