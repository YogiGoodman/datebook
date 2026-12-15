import 'package:datebook/ui/coming_up/widgets/stack_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const two = StackGeometry(leftPileX: -344, behindCount: 2);
const one = StackGeometry(leftPileX: -344, behindCount: 1);

CardPlacement? at(int index, double page, [StackGeometry geometry = two]) =>
    placeCard(index: index, page: page, geometry: geometry);

void main() {
  group('FR-001 placement at rest', () {
    test('the front card sits at rest in its own colour', () {
      expect(at(3, 3), const CardPlacement(offset: Offset.zero, depthMix: 0));
    });

    test('D55 the next two show their top edges 16pt and 30pt up', () {
      expect(
        at(4, 3),
        const CardPlacement(offset: Offset(0, -16), depthMix: 0.25),
      );
      expect(
        at(5, 3),
        const CardPlacement(offset: Offset(0, -30), depthMix: 0.5),
      );
    });

    test('D55 the card just seen rests on the left pile', () {
      expect(
        at(2, 3),
        const CardPlacement(offset: Offset(-344, 0), depthMix: 0.4),
      );
    });

    test('FR-002 only four cards are built', () {
      expect(paintOrder(page: 3, itemCount: 20, geometry: two), [5, 4, 3, 2]);
    });

    test('the first card has nothing on the left pile', () {
      expect(paintOrder(page: 0, itemCount: 20, geometry: two), [2, 1, 0]);
    });

    test('D63 the last card has no edges above it', () {
      expect(paintOrder(page: 9, itemCount: 10, geometry: two), [9, 8]);
    });
  });

  group('FR-001 placement mid-swipe', () {
    test('the moving card slides left in full colour', () {
      expect(
        at(3, 3.5),
        const CardPlacement(offset: Offset(-172, 0), depthMix: 0),
      );
    });

    test('the next card rises halfway to the front', () {
      expect(
        at(4, 3.5),
        const CardPlacement(offset: Offset(0, -8), depthMix: 0.125),
      );
    });

    test('a third card appears under the far edge', () {
      expect(
        at(6, 3.5),
        const CardPlacement(offset: Offset(0, -30), depthMix: 0.5),
      );
    });

    test('the old left pile card stays under the arriving one', () {
      expect(
        at(2, 3.5),
        const CardPlacement(offset: Offset(-344, 0), depthMix: 0.4),
      );
    });

    test('FR-002 at most one more card on each side', () {
      expect(paintOrder(page: 3.5, itemCount: 20, geometry: two), [
        6,
        5,
        4,
        2,
        3,
      ]);
    });

    test('the moving card is always painted last', () {
      expect(paintOrder(page: 3.2, itemCount: 20, geometry: two).last, 3);
    });
  });

  group('S6.4 one card behind under 480pt tall', () {
    test('shows one edge', () {
      expect(paintOrder(page: 3, itemCount: 20, geometry: one), [4, 3, 2]);
      expect(
        at(4, 3, one),
        const CardPlacement(offset: Offset(0, -16), depthMix: 0.25),
      );
    });
  });

  test('S2.3 the deck follows an iOS bounce past either end', () {
    expect(
      deckShift(page: -0.1, lastIndex: 9, pageWidth: 300),
      closeTo(30, 1e-9),
    );
    expect(
      deckShift(page: 9.2, lastIndex: 9, pageWidth: 300),
      closeTo(-60, 1e-9),
    );
    expect(deckShift(page: 4, lastIndex: 9, pageWidth: 300), 0);
  });

  test('StackGeometry.forCard leaves 18pt of the left pile showing', () {
    final geometry = StackGeometry.forCard(
      const Rect.fromLTWH(28, 30, 334, 500),
      behindCount: 2,
    );

    expect(28 + 334 + geometry.leftPileX, 18);
  });
}
