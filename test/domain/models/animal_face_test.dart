import 'dart:io';

import 'package:datebook/domain/models/animal_face.dart';
import 'package:datebook/domain/models/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FR-001 there are 20 single animals and one couple', () {
    expect(
      AnimalFace.values.where((f) => f != AnimalFace.couple),
      hasLength(20),
    );
    expect(AnimalFace.values.first, AnimalFace.couple);
  });

  test('FR-005 the grid keeps the order of the set', () {
    expect(AnimalFace.offeredFor(OccasionKind.birthday).map((f) => f.name), [
      'bear', 'bunny', 'cat', 'puppy', 'panda', 'koala', 'lion', 'monkey', //
      'hamster', 'frog', 'owl', 'penguin', 'pig', 'mouse', 'tiger', //
      'raccoon', 'cow', 'chick', 'polarBear', 'octopus',
    ]);
  });

  test('S20.4 the couple face is offered first, on anniversaries only', () {
    expect(
      AnimalFace.offeredFor(OccasionKind.anniversary).first,
      AnimalFace.couple,
    );
    expect(
      AnimalFace.offeredFor(OccasionKind.birthday),
      isNot(contains(AnimalFace.couple)),
    );
  });

  test('FR-012 In memory and Other days offer no animals', () {
    expect(AnimalFace.offeredFor(OccasionKind.memorial), isEmpty);
    expect(AnimalFace.offeredFor(OccasionKind.other), isEmpty);
  });

  test('FR-001 every face is bundled as a JPEG', () {
    for (final face in AnimalFace.values) {
      final bytes = File(face.asset).readAsBytesSync();
      expect(bytes.take(2), [0xFF, 0xD8], reason: face.asset);
    }
  });

  test('SC-002 the faces add less than 1 MB', () {
    final total = AnimalFace.values.fold<int>(
      0,
      (sum, face) => sum + File(face.asset).lengthSync(),
    );
    expect(total, lessThan(1024 * 1024));
  });
}
