import 'dart:convert';

import 'package:datebook/domain/contract/csv_writer.dart';
import 'package:datebook/domain/contract/datebook_writer.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/domain/contract/ics_writer.dart';
import 'package:datebook/domain/contract/vcard_writer.dart';

/// [set] as a file in [format] (spec 013 FR-001).
List<int> writeExportFile(ExportFormat format, ExportSet set) =>
    switch (format) {
      ExportFormat.datebook => writeDatebook(set),
      ExportFormat.vCard => utf8.encode(writeVCard(set)),
      ExportFormat.iCalendar => utf8.encode(writeICalendar(set)),
      ExportFormat.csv => utf8.encode(writeCsv(set)),
    };
