import 'package:datebook/ui/core/ui/card_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('S6.1 a phone card is the width minus 28pt margins', () {
    final rect = cardRect(const Size(390, 640), behindCount: 2);

    expect(rect, const Rect.fromLTWH(28, 30, 334, 610));
  });

  test('S6.2 a wide window centres the card at 430pt', () {
    final rect = cardRect(const Size(1024, 700), behindCount: 2);

    expect(rect.width, 430);
    expect(rect.center.dx, 512);
  });

  test('S6.4 under 480pt tall, one card shows behind', () {
    expect(behindCountFor(400), 1);
    expect(behindCountFor(480), 2);
    expect(cardRect(const Size(800, 300), behindCount: 1).top, 16);
  });

  test('D15 window classes', () {
    expect(windowClassOf(599), WindowClass.compact);
    expect(windowClassOf(600), WindowClass.medium);
    expect(windowClassOf(840), WindowClass.expanded);
  });
}
