import 'dart:convert';
import 'dart:io';

import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const _res = 'android/app/src/main/res';
const _colorset =
    'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json';

Color _hex(String hex) =>
    Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

Color _androidColor(String values) {
  final xml = File('$_res/$values/colors.xml').readAsStringSync();
  final match = RegExp(
    r'<color name="launch_background">(#[0-9A-Fa-f]{6})</color>',
  ).firstMatch(xml);
  expect(match, isNotNull, reason: '$values/colors.xml');
  return _hex(match!.group(1)!);
}

Color _iosColor({required bool dark}) {
  final json =
      jsonDecode(File(_colorset).readAsStringSync()) as Map<String, dynamic>;
  final entry = (json['colors'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((c) {
        final appearances = c['appearances'] as List?;
        return dark == (appearances?.isNotEmpty ?? false);
      });
  final c =
      (entry['color'] as Map<String, dynamic>)['components']
          as Map<String, dynamic>;
  String part(String key) =>
      (c[key] as String).replaceFirst('0x', '').padLeft(2, '0');
  return _hex(part('red') + part('green') + part('blue'));
}

void main() {
  group('008 S1.1 the launch colours match the first screen', () {
    test('iOS light and dark', () {
      expect(_iosColor(dark: false), AppColors.pageLight);
      expect(_iosColor(dark: true), AppColors.pageDarkIOS);
      final storyboard = File('ios/Runner/Base.lproj/LaunchScreen.storyboard')
          .readAsStringSync();
      expect(
        storyboard,
        contains('<color key="backgroundColor" name="LaunchBackground"/>'),
      );
      expect(storyboard, isNot(contains('<imageView')));
    });

    test('Android light and dark', () {
      expect(_androidColor('values'), AppColors.pageLight);
      expect(_androidColor('values-night'), AppColors.pageDark);
      for (final dir in ['drawable', 'drawable-v21']) {
        expect(
          File('$_res/$dir/launch_background.xml').readAsStringSync(),
          contains('@color/launch_background'),
          reason: dir,
        );
      }
    });

    test('Android keeps the colour until Flutter draws', () {
      for (final values in ['values', 'values-night']) {
        final styles = File('$_res/$values/styles.xml').readAsStringSync();
        expect(
          RegExp(
                r'<item name="android:windowBackground">@color/launch_background</item>',
              ).allMatches(styles).length +
              RegExp(
                r'<item name="android:windowBackground">@drawable/launch_background</item>',
              ).allMatches(styles).length,
          2,
          reason: '$values: LaunchTheme and NormalTheme',
        );
        expect(styles, isNot(contains('?android:colorBackground')));
      }
    });

    test('Android 12 splash is plain in the page colour', () {
      for (final values in ['values-v31', 'values-night-v31']) {
        final styles = File('$_res/$values/styles.xml').readAsStringSync();
        expect(
          styles,
          contains(
            '<item name="android:windowSplashScreenBackground">'
            '@color/launch_background</item>',
          ),
          reason: values,
        );
        expect(
          styles,
          contains(
            '<item name="android:windowSplashScreenAnimatedIcon">'
            '@drawable/splash_icon_none</item>',
          ),
          reason: values,
        );
      }
    });
  });
}
