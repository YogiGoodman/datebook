import 'package:datebook/domain/models/ids.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FR-010 ids are distinct UUID version 4 strings', () {
    final uuidV4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final ids = List.generate(100, (_) => newId());

    expect(ids, everyElement(matches(uuidV4)));
    expect(ids.toSet(), hasLength(100));
  });
}
