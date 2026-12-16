import 'package:datebook/domain/contract/read_import_file.dart';
import 'package:file_picker/file_picker.dart';

export 'package:datebook/domain/contract/read_import_file.dart' show PickedFile;

abstract interface class FilePickService {
  /// Opens the system document picker; null when cancelled.
  Future<PickedFile?> pick();
}

final class FilePickServiceLocal implements FilePickService {
  const FilePickServiceLocal();

  // Any type: Android has no type for `.datebook`; the readers refuse other
  // files.
  @override
  Future<PickedFile?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return (name: file.name, bytes: await file.readAsBytes());
  }
}
