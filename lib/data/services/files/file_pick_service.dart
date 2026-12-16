import 'package:file_picker/file_picker.dart';

/// A file the person picked: its name, for its kind, and its bytes.
typedef PickedFile = ({String name, List<int> bytes});

abstract interface class FilePickService {
  /// Opens the system document picker; null when cancelled.
  Future<PickedFile?> pick();
}

final class FilePickServiceLocal implements FilePickService {
  const FilePickServiceLocal();

  // Any type: iOS only filters by types an app declares, and `.datebook`
  // is declared in the next pull request; the readers refuse other files.
  @override
  Future<PickedFile?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return (name: file.name, bytes: await file.readAsBytes());
  }
}
