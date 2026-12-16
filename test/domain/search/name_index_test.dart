import 'package:datebook/domain/search/name_index.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final cards = [
    (id: 'a', names: ['Ann Lee']),
    (id: 'b', names: ['Priya Shah']),
    (id: 'c', names: ['Sam Okafor', 'Kathleen Okafor']),
    (id: 'd', names: ['Priya Shah']),
  ];
  final index = NameIndex(cards, (card) => card.names);
  List<String> ids(String query) => [
    for (final card in index.search(query)) card.id,
  ];

  test('FR-001 contains, soonest first, either person of a couple', () {
    expect(ids('lee'), ['a', 'c']);
    expect(ids('KATH'), ['c']);
    expect(ids('  shah '), ['b', 'd']);
    expect(ids('zed'), isEmpty);
    expect(ids(''), isEmpty);
  });

  test('a person with two dates is found twice', () {
    expect(ids('pri'), ['b', 'd']);
  });
}
