/// The content lines vCard (RFC 6350) and iCalendar (RFC 5545) share.
library;

import 'dart:convert';

/// Joins folded lines: a line that starts with a space or tab continues
/// the one before (RFC 6350 §3.2), as does a quoted-printable soft break.
List<String> unfoldLines(String text) {
  final raw = text
      .replaceFirst('﻿', '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  final out = <String>[];
  for (final line in raw) {
    if (out.isNotEmpty && (line.startsWith(' ') || line.startsWith('\t'))) {
      out.last += line.substring(1);
    } else if (out.isNotEmpty &&
        out.last.endsWith('=') &&
        out.last.toUpperCase().contains('QUOTED-PRINTABLE')) {
      out.last = out.last.substring(0, out.last.length - 1) + line;
    } else {
      out.add(line);
    }
  }
  return out;
}

List<String> splitUnescaped(String value, String separator) {
  final parts = <String>[];
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    if (char == r'\' && i + 1 < value.length) {
      buffer.write(value.substring(i, i + 2));
      i++;
    } else if (char == separator) {
      parts.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(char);
    }
  }
  return parts..add(buffer.toString());
}

String unescapeText(String value) => value
    .replaceAll(r'\n', '\n')
    .replaceAll(r'\N', '\n')
    .replaceAllMapped(RegExp(r'\\([,;\\])'), (m) => m.group(1)!);

final class ContentLine {
  ContentLine(this.group, this.name, this.params, this.value);

  final String? group;
  final String name;
  final Map<String, String> params;
  final String value;

  /// The value with quoted-printable decoded.
  String get decoded {
    if (params['ENCODING']?.toUpperCase() != 'QUOTED-PRINTABLE') return value;
    final bytes = <int>[];
    for (var i = 0; i < value.length; i++) {
      final hex = i + 2 < value.length ? value.substring(i + 1, i + 3) : '';
      if (value[i] == '=' && RegExp(r'^[0-9A-Fa-f]{2}$').hasMatch(hex)) {
        bytes.add(int.parse(hex, radix: 16));
        i += 2;
      } else {
        bytes.addAll(utf8.encode(value[i]));
      }
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  String get text => unescapeText(decoded);

  static ContentLine? parse(String raw) {
    var quoted = false;
    var colon = -1;
    for (var i = 0; i < raw.length; i++) {
      if (raw[i] == '"') quoted = !quoted;
      if (raw[i] == ':' && !quoted) {
        colon = i;
        break;
      }
    }
    if (colon <= 0) return null;
    final head = raw.substring(0, colon).split(';');
    final nameParts = head.first.split('.');
    final params = <String, String>{};
    for (final param in head.skip(1)) {
      final eq = param.indexOf('=');
      if (eq < 0) {
        // vCard 2.1's bare parameters, such as QUOTED-PRINTABLE.
        params[param.toUpperCase() == 'QUOTED-PRINTABLE'
                ? 'ENCODING'
                : 'TYPE'] =
            param;
      } else {
        params[param.substring(0, eq).toUpperCase()] = param
            .substring(eq + 1)
            .replaceAll('"', '');
      }
    }
    return ContentLine(
      nameParts.length > 1 ? nameParts.first.toLowerCase() : null,
      nameParts.last.toUpperCase(),
      params,
      raw.substring(colon + 1),
    );
  }
}

/// Escapes a text value: backslash, comma, semicolon and line breaks.
String escapeText(String value) => value
    .replaceAll(r'\', r'\\')
    .replaceAll(',', r'\,')
    .replaceAll(';', r'\;')
    .replaceAll('\r\n', r'\n')
    .replaceAll('\n', r'\n');

/// Folds [line] into lines of at most 75 octets, each continuation starting
/// with a space, without splitting a character (RFC 6350 §3.2).
String foldLine(String line) {
  const limit = 75;
  final out = StringBuffer();
  var octets = 0;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = utf8.encode(char).length;
    if (octets + size > limit) {
      out.write('\r\n ');
      octets = 1;
    }
    out.write(char);
    octets += size;
  }
  return out.toString();
}
