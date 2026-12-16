import 'dart:io';

/// A file from `test/fixtures/import/`.
String fixture(String name) =>
    File('test/fixtures/import/$name').readAsStringSync();

List<int> fixtureBytes(String name) =>
    File('test/fixtures/import/$name').readAsBytesSync();
