import 'dart:io';

import 'package:datebook/data/services/photos/photo_picker.dart';
import 'package:datebook/domain/models/ids.dart';
import 'package:datebook/utils/result.dart';

/// People's photos: files in a `photos` folder beside the database, named
/// in `Person.photoPath` by file name only (data model).
abstract interface class PhotoRepository {
  /// The folder's absolute path, for showing a photo.
  Future<String> directory();

  /// Picks and stores a photo; its file name, or Ok(null) when cancelled.
  Future<Result<String?>> choose({required double maxSize});

  /// Stores a photo that came with an import; its file name.
  Future<Result<String>> store(List<int> bytes);

  /// A stored photo's bytes, for an export; null when it's gone.
  Future<List<int>?> read(String fileName);

  Future<void> delete(String fileName);
}

final class PhotoRepositoryLocal implements PhotoRepository {
  PhotoRepositoryLocal(this._picker, this._base);

  final PhotoPicker _picker;
  final Future<Directory> Function() _base;

  @override
  Future<String> directory() async => _join((await _base()).path, 'photos');

  @override
  Future<Result<String?>> choose({required double maxSize}) =>
      Result.guard(() async {
        final picked = await _picker.pick(maxSize: maxSize);
        if (picked == null) return null;
        final folder = await Directory(await directory()).create();
        final name = '${newId()}.jpg';
        await File(picked).copy(_join(folder.path, name));
        return name;
      });

  @override
  Future<Result<String>> store(List<int> bytes) => Result.guard(() async {
    final folder = await Directory(await directory()).create();
    final name = '${newId()}.jpg';
    await File(_join(folder.path, name)).writeAsBytes(bytes);
    return name;
  });

  @override
  Future<List<int>?> read(String fileName) async {
    final file = File(_join(await directory(), fileName));
    return file.existsSync() ? file.readAsBytes() : null;
  }

  @override
  Future<void> delete(String fileName) async {
    final file = File(_join(await directory(), fileName));
    if (file.existsSync()) await file.delete();
  }

  static String _join(String folder, String name) =>
      '$folder${Platform.pathSeparator}$name';
}
