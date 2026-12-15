import 'dart:io';

import 'package:datebook/data/repositories/photos/photo_repository.dart';
import 'package:datebook/data/services/photos/photo_picker.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

final class FakePicker implements PhotoPicker {
  String? path;
  Object? error;
  double? maxSize;

  @override
  Future<String?> pick({required double maxSize}) async {
    this.maxSize = maxSize;
    if (error case final error?) throw error;
    return path;
  }
}

void main() {
  late Directory base;
  late FakePicker picker;
  late PhotoRepositoryLocal photos;

  setUp(() {
    base = Directory.systemTemp.createTempSync('photos_test');
    picker = FakePicker();
    photos = PhotoRepositoryLocal(picker, () async => base);
  });
  tearDown(() => base.deleteSync(recursive: true));

  test('S5.1 a picked photo is copied into the photos folder', () async {
    final picked = File('${base.path}/picked.jpg')..writeAsBytesSync([1, 2]);
    picker.path = picked.path;

    final result = await photos.choose(maxSize: 588);

    final name = (result as Ok<String?>).value!;
    expect(name, endsWith('.jpg'));
    expect(name, isNot(contains('/')));
    expect(File('${await photos.directory()}/$name').readAsBytesSync(), [1, 2]);
    expect(picker.maxSize, 588);
  });

  test('a cancelled pick stores nothing', () async {
    expect(
      await photos.choose(maxSize: 588),
      isA<Ok<String?>>().having((ok) => ok.value, 'value', isNull),
    );
    expect(Directory(await photos.directory()).existsSync(), isFalse);
  });

  test('a failed pick is an error, not a throw', () async {
    picker.error = StateError('no access');

    expect(await photos.choose(maxSize: 588), isA<Err<String?>>());
  });

  test('delete removes the file, and a missing one is fine', () async {
    final folder = Directory(await photos.directory())..createSync();
    final file = File('${folder.path}/a.jpg')..writeAsBytesSync([1]);

    await photos.delete('a.jpg');
    await photos.delete('a.jpg');

    expect(file.existsSync(), isFalse);
  });
}
