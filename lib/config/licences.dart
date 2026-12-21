import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The Fluent Emoji notice, word for word as Microsoft publishes it.
const fluentEmojiLicence = 'assets/avatars/LICENSE.txt';

/// Adds the notices of bundled work that isn't a package to the
/// Open-source licences page, beside the packages' own (spec 020 FR-009).
void registerLicences() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Fluent Emoji',
    ], await rootBundle.loadString(fluentEmojiLicence));
  });
}
