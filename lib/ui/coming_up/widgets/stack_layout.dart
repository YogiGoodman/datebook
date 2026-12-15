import 'dart:ui';

import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';

/// What [placeCard] needs to know about the window.
final class StackGeometry {
  /// [leftPileX] is how far left a card on the left pile sits from the front
  /// card's rest position, so that [AppSizes.leftPileVisible] of it shows.
  const StackGeometry({required this.leftPileX, required this.behindCount});

  /// For a front card at [cardRect] in a window whose left edge is at 0.
  StackGeometry.forCard(Rect cardRect, {required this.behindCount})
    : leftPileX = AppSizes.leftPileVisible - cardRect.right;

  final double leftPileX;
  final int behindCount;
}

final class CardPlacement {
  const CardPlacement({required this.offset, required this.depthMix});

  /// From the front card's rest position.
  final Offset offset;

  /// 0 is the card's own colour, 1 the page colour (D80).
  final double depthMix;

  @override
  bool operator ==(Object other) =>
      other is CardPlacement &&
      other.offset == offset &&
      other.depthMix == depthMix;

  @override
  int get hashCode => Object.hash(offset, depthMix);

  @override
  String toString() => 'CardPlacement($offset, $depthMix)';
}

const _edges = [0.0, -AppSizes.stackEdgeNear, -AppSizes.stackEdgeFar];
const _mixes = [0.0, AppDepth.near, AppDepth.far];

/// Where the card at [index] sits when the pager is at [page], or null when it
/// isn't built (FR-001, FR-002). [page] must already be clamped to the stack.
CardPlacement? placeCard({
  required int index,
  required double page,
  required StackGeometry geometry,
}) {
  final d = index - page;
  final behind = geometry.behindCount;
  if (d >= behind + 1 || d <= -2) return null;
  if (d >= behind) {
    return CardPlacement(
      offset: Offset(0, _edges[behind]),
      depthMix: _mixes[behind],
    );
  }
  if (d >= 0) {
    final step = d.floor();
    final t = d - step;
    return CardPlacement(
      offset: Offset(0, lerpDouble(_edges[step], _edges[step + 1], t)!),
      depthMix: lerpDouble(_mixes[step], _mixes[step + 1], t)!,
    );
  }
  if (d > -1) {
    return CardPlacement(
      offset: Offset(geometry.leftPileX * -d, 0),
      depthMix: 0,
    );
  }
  return CardPlacement(
    offset: Offset(geometry.leftPileX, 0),
    depthMix: AppDepth.leftPile,
  );
}

/// The built cards, bottom first: the cards ahead from the furthest to the
/// front, then the left pile from the oldest to the moving card.
List<int> paintOrder({
  required double page,
  required int itemCount,
  required StackGeometry geometry,
}) {
  final ahead = <int>[];
  final left = <int>[];
  for (var i = 0; i < itemCount; i++) {
    if (placeCard(index: i, page: page, geometry: geometry) == null) continue;
    (i - page >= 0 ? ahead : left).add(i);
  }
  return [...ahead.reversed, ...left];
}

/// How far the whole deck moves while the page runs past either end, which
/// is what makes the iOS bounce visible (D56).
double deckShift({
  required double page,
  required int lastIndex,
  required double pageWidth,
}) {
  if (page < 0) return -page * pageWidth;
  if (page > lastIndex) return -(page - lastIndex) * pageWidth;
  return 0;
}
