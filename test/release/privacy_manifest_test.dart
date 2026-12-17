import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The value after [key] in an Apple property list, as written.
String? _after(String plist, String key) => RegExp(
  '<key>${RegExp.escape(key)}</key>\\s*(<[^>]+/>|<array/>|<array>[\\s\\S]*?</array>)',
).firstMatch(plist)?.group(1);

void main() {
  final manifest = File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();

  test('015 S2.2 the manifest says no tracking and no data collected', () {
    expect(_after(manifest, 'NSPrivacyTracking'), '<false/>');
    expect(_after(manifest, 'NSPrivacyTrackingDomains'), '<array/>');
    expect(_after(manifest, 'NSPrivacyCollectedDataTypes'), '<array/>');
  });

  test('015 S2.2 it gives reasons for file timestamps only', () {
    final types = RegExp('<string>(NSPrivacyAccessedAPICategory\\w+)</string>')
        .allMatches(manifest)
        .map((m) => m.group(1));
    expect(types, ['NSPrivacyAccessedAPICategoryFileTimestamp']);
    expect(manifest, contains('<string>C617.1</string>'));
    expect(manifest, contains('<string>3B52.1</string>'));
  });

  test('015 S2.2 Runner copies the manifest into the app', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    expect(project, contains('/* PrivacyInfo.xcprivacy in Resources */,'));
  });

  test('015 export compliance: no encryption of its own', () {
    final info = File('ios/Runner/Info.plist').readAsStringSync();
    expect(_after(info, 'ITSAppUsesNonExemptEncryption'), '<false/>');
  });
}
