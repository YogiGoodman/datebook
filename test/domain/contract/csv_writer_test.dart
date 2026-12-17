import 'package:datebook/domain/contract/csv_reader.dart';
import 'package:datebook/domain/contract/csv_writer.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_fixture.dart';

void main() {
  final text = writeCsv(exportSet());

  test('S2.3 one row per date, YYYY-MM-DD or --MM-DD', () {
    final lines = text.substring(1).split('\r\n');
    expect(lines.first, 'name,kind,date,label,circles');
    expect(lines[1], 'Sam,birthday,1966-12-10,,"Family; Work, old"');
    expect(lines[2], 'Leah,birthday,--02-29,,Family');
    expect(lines[3], 'Sam & Leah,anniversary,2016-06-14,,"Family; Work, old"');
    expect(lines[4], 'Grandad,memorial,--03-01,,');
    expect(lines[5], 'Sam,other,2020-07-04,Graduation,"Family; Work, old"');
  });

  test('quotes, commas and a BOM', () {
    expect(text, startsWith('\u{FEFF}name'));
    expect(text, contains('"Zoë Ångström-Ñuñez, the 3rd",birthday,--01-05'));
  });

  test('round-trips through the CSV reader, couples too', () {
    final preview = readCsv(text, today: exportToday, dayFirst: true);
    expect(preview.skipped, 0);
    expect(
      [
        for (final c in preview.cards)
          (
            c.people.map((p) => p.name).join(' | '),
            c.kind,
            c.month,
            c.day,
            c.year,
            c.label,
          ),
      ],
      [
        ('Sam', OccasionKind.birthday, 12, 10, 1966, null),
        ('Leah', OccasionKind.birthday, 2, 29, null, null),
        ('Sam | Leah', OccasionKind.anniversary, 6, 14, 2016, null),
        ('Grandad', OccasionKind.memorial, 3, 1, null, null),
        ('Sam', OccasionKind.other, 7, 4, 2020, 'Graduation'),
        (zoe.name, OccasionKind.birthday, 1, 5, null, null),
      ],
    );
  });
}
