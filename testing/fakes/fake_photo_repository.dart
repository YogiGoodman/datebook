import 'package:datebook/data/repositories/photos/photo_repository.dart';
import 'package:datebook/utils/result.dart';

final class FakePhotoRepository implements PhotoRepository {
  /// What the next [choose] picks; null is a cancel.
  String? next;
  final chosen = <String>[];
  final deleted = <String>[];
  double? maxSize;

  @override
  Future<String> directory() async => '/photos';

  @override
  Future<Result<String?>> choose({required double maxSize}) async {
    this.maxSize = maxSize;
    if (next case final name?) chosen.add(name);
    return Result.ok(next);
  }

  /// Bytes stored by imports, by the file name given.
  final stored = <String, List<int>>{};

  @override
  Future<Result<String>> store(List<int> bytes) async {
    final name = 'stored-${stored.length}.jpg';
    stored[name] = bytes;
    return Result.ok(name);
  }

  /// Bytes [read] returns, by file name.
  final files = <String, List<int>>{};

  @override
  Future<List<int>?> read(String fileName) async => files[fileName];

  @override
  Future<void> delete(String fileName) async => deleted.add(fileName);
}
