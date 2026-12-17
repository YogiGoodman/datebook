import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

abstract interface class ShareService {
  /// Writes [bytes] as [name] in the temporary folder and opens the system
  /// share sheet with it, pointing at [origin] on iPad.
  Future<void> shareFile(String name, List<int> bytes, {Rect? origin});
}

final class ShareServiceLocal implements ShareService {
  const ShareServiceLocal();

  @override
  Future<void> shareFile(String name, List<int> bytes, {Rect? origin}) async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: _mimeType(name))],
        title: name,
        sharePositionOrigin: origin,
      ),
    );
  }

  static String _mimeType(String name) => switch (name.split('.').last) {
    'vcf' => 'text/vcard',
    'ics' => 'text/calendar',
    'csv' => 'text/csv',
    'png' => 'image/png',
    // A .datebook file is a zip; Gmail on iPhone refuses unknown types.
    'datebook' => 'application/zip',
    _ => 'application/octet-stream',
  };
}
