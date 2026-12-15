import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// "Sam & Leah" or "Ana, Ben & Cat", from ARB messages so each language
/// orders them its own way.
String joinNames(AppLocalizations strings, List<String> names) =>
    switch (names) {
      [final only] => only,
      [final a, final b] => strings.namesTwo(a, b),
      [...final rest, final last] => strings.namesMany(rest.join(', '), last),
      [] => '',
    };

/// The device's own locale for dates, even when messages fall back to
/// another language, so en-GB reads "10 January" and en-US "January 10".
/// Needs `initializeDateFormatting()` to have completed.
String dateLocaleFor(List<Locale> deviceLocales, AppLocalizations strings) =>
    Intl.verifiedLocale(
      deviceLocales.isEmpty ? null : deviceLocales.first.toLanguageTag(),
      DateFormat.localeExists,
      onFailure: (_) => strings.localeName,
    ) ??
    strings.localeName;
