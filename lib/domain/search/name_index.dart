import 'package:datebook/domain/search/fold.dart';

/// Finds items by any of their names, keeping the order they were given in
/// (FR-001). Built once per list; [search] folds only the query.
class NameIndex<T> {
  NameIndex(List<T> items, Iterable<String> Function(T item) namesOf)
    : _entries = [
        for (final item in items)
          (item: item, names: [for (final name in namesOf(item)) fold(name)]),
      ];

  final List<({T item, List<String> names})> _entries;

  List<T> search(String query) {
    final folded = fold(query.trim());
    if (folded.isEmpty) return const [];
    return [
      for (final entry in _entries)
        if (entry.names.any((name) => name.contains(folded))) entry.item,
    ];
  }
}
