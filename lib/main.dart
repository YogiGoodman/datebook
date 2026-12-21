import 'package:datebook/config/licences.dart';
import 'package:datebook/ui/core/datebook_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  await initializeDateFormatting();
  registerLicences();
  runApp(const ProviderScope(child: DatebookApp()));
}
