import 'package:datebook/data/services/files/file_pick_service.dart';

final class FakeFilePickService implements FilePickService {
  /// What the next [pick] returns; null is a cancel.
  PickedFile? next;

  @override
  Future<PickedFile?> pick() async => next;
}
