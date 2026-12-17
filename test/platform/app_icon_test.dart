import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

const _res = 'android/app/src/main/res';
const _iconset = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

/// Width, height and PNG colour type, read from the IHDR chunk.
({int width, int height, int colorType}) _png(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  expect(bytes.sublist(1, 4), utf8.encode('PNG'), reason: path);
  return (
    width: data.getUint32(16),
    height: data.getUint32(20),
    colorType: bytes[25],
  );
}

void main() {
  group('017 S1 the iOS icon has light, dark and tinted appearances', () {
    final json = jsonDecode(
      File('$_iconset/Contents.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final images = (json['images'] as List).cast<Map<String, dynamic>>();

    String? look(Map<String, dynamic> image) {
      final appearances = image['appearances'] as List?;
      if (appearances == null) return null;
      return (appearances.single as Map<String, dynamic>)['value'] as String;
    }

    test('one 1024 image per appearance and nothing else', () {
      expect(images.map(look), unorderedEquals([null, 'dark', 'tinted']));
      for (final image in images) {
        expect(image['size'], '1024x1024');
        expect(image['idiom'], 'universal');
      }
    });

    test('each image is 1024 x 1024 with no alpha channel', () {
      for (final image in images) {
        final png = _png('$_iconset/${image['filename']}');
        expect((png.width, png.height), (1024, 1024));
        // 2 is truecolour without alpha; the App Store rejects alpha.
        expect(png.colorType, 2, reason: '${image['filename']}');
      }
    });
  });

  group('017 S2 the Android icon is adaptive with a monochrome layer', () {
    test('launcher and round launcher name all three layers', () {
      for (final name in ['ic_launcher', 'ic_launcher_round']) {
        final xml = File('$_res/mipmap-anydpi-v26/$name.xml')
            .readAsStringSync();
        for (final layer in ['background', 'foreground', 'monochrome']) {
          expect(
            xml,
            contains('android:drawable="@mipmap/ic_launcher_$layer"'),
            reason: name,
          );
        }
      }
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
      expect(
        manifest,
        contains('android:roundIcon="@mipmap/ic_launcher_round"'),
      );
    });

    test('every density has 108dp layers and 48dp legacy icons', () {
      _densities.forEach((density, scale) {
        final dir = '$_res/mipmap-$density';
        final layer = (108 * scale).floor();
        for (final part in ['background', 'foreground', 'monochrome']) {
          final png = _png('$dir/ic_launcher_$part.png');
          expect((png.width, png.height), (layer, layer), reason: '$dir $part');
        }
        final legacy = (48 * scale).floor();
        for (final name in ['ic_launcher', 'ic_launcher_round']) {
          final png = _png('$dir/$name.png');
          expect(
            (png.width, png.height),
            (legacy, legacy),
            reason: '$dir $name',
          );
        }
      });
    });
  });

  group('017 S3 the Android notification icon is a white silhouette', () {
    test('every density has a 24dp icon with alpha', () {
      _densities.forEach((density, scale) {
        final png = _png('$_res/drawable-$density/ic_notification.png');
        final size = (24 * scale).floor();
        expect((png.width, png.height), (size, size), reason: density);
        // 6 is truecolour with alpha: a silhouette on transparency.
        expect(png.colorType, 6, reason: density);
      });
    });

    test('notifications use it and release builds keep it', () {
      expect(
        File('lib/data/services/notifications/notification_service_local.dart')
            .readAsStringSync(),
        contains("AndroidInitializationSettings('@drawable/ic_notification')"),
      );
      expect(
        File('$_res/raw/keep.xml').readAsStringSync(),
        contains('tools:keep="@drawable/ic_notification"'),
      );
    });
  });
}
