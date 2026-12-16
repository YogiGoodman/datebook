import 'dart:async';

import 'package:datebook/data/services/files/file_pick_service.dart';
import 'package:datebook/data/services/files/opened_file_service.dart';

final class FakeOpenedFileService implements OpenedFileService {
  final _controller = StreamController<PickedFile>.broadcast();

  /// Opens [file] in Datebook, as Files, Mail or the share sheet would.
  void open(PickedFile file) => _controller.add(file);

  @override
  Stream<PickedFile> get files => _controller.stream;
}
