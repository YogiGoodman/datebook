import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A CupertinoIcons glyph with no font bundled draws as a "?" box.
  test('the app bundles the font for both icon sets', () async {
    final manifest = await rootBundle.loadString('FontManifest.json');
    expect(manifest, contains('MaterialIcons'));
    expect(manifest, contains('packages/cupertino_icons/CupertinoIcons'));
  });
}
