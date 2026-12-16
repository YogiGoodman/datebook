import 'package:unorm_dart/unorm_dart.dart' as unorm;

// Only the combining diacritics blocks: vowel signs in scripts such as
// Devanagari are letters to their readers, not accents.
final _accents = RegExp('[̀-ͯ᪰-᫿᷀-᷿⃐-⃿︠-︯]');

/// Folds [text] for matching: accents dropped, lower case, and the Turkish
/// dotless ı read as i, so "Zoë", "ZOE" and "zoe" fold alike (FR-002).
String fold(String text) => unorm
    .nfc(unorm.nfd(text).replaceAll(_accents, ''))
    .toLowerCase()
    .replaceAll('ı', 'i');
