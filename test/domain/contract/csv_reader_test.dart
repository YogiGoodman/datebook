import 'package:datebook/domain/contract/csv_reader.dart';
import 'package:datebook/domain/contract/import_preview.dart';
import 'package:datebook/domain/dates/local_date.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

const today = LocalDate(2026, 12, 16);

List<(String, OccasionKind, int, int, int?, String?)> facts(ImportPreview p) =>
    [
      for (final c in p.cards)
        (c.people.single.name, c.kind, c.month, c.day, c.year, c.label),
    ];

void main() {
  test('Excel, Numbers and Google Sheets CSVs', () {
    final excel = readCsv(fixture('excel.csv'), today: today, dayFirst: true);
    expect(facts(excel), [
      ('Mum Jones', OccasionKind.birthday, 12, 10, 1966, null),
      ('Priya Shah', OccasionKind.birthday, 8, 12, null, null),
      ('Okafor, Sam', OccasionKind.anniversary, 6, 14, 2016, null),
      ('Grandad', OccasionKind.other, 6, 23, null, 'Name day'),
    ]);
    expect(excel.skipped, 1);

    final numbers = readCsv(
      fixture('numbers_us.csv'),
      today: today,
      dayFirst: false,
    );
    expect(facts(numbers).first, (
      'Mum Jones',
      OccasionKind.birthday,
      12,
      10,
      1966,
      null,
    ));

    final sheets = readCsv(
      fixture('google_sheets.csv'),
      today: today,
      dayFirst: true,
    );
    expect(facts(sheets), [
      ('Ann Lee', OccasionKind.birthday, 1, 5, null, null),
      ('Sam "Sammy" Okafor', OccasionKind.birthday, 3, 7, 1988, null),
    ]);
  });

  test('semicolons, a BOM and quotes', () {
    final p = readCsv(
      fixture('excel_semicolon.csv'),
      today: today,
      dayFirst: true,
    );
    expect(facts(p), [
      ('Mum Jones', OccasionKind.birthday, 12, 10, 1966, null),
      ('Lily Leap', OccasionKind.birthday, 2, 29, null, null),
      ('Old Friend', OccasionKind.memorial, 4, 3, 1998, null),
    ]);
  });

  test('re-saved dates in the region order', () {
    const csv = 'name,date\nA,04/03/1990\n';
    expect(readCsv(csv, today: today, dayFirst: true).cards.single.month, 3);
    expect(readCsv(csv, today: today, dayFirst: false).cards.single.month, 4);
  });

  test('no name or date column is unreadable', () {
    expect(
      readCsv('who,when\n', today: today, dayFirst: true).problem,
      ImportProblem.unreadable,
    );
  });
}
