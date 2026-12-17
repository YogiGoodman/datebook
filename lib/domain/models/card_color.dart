/// The twelve palette names stored in `people.color` and `circles.color`, in
/// hue order (D06, D125).
enum CardColor {
  peach,
  coral,
  butter,
  sand,
  sage,
  mint,
  lagoon,
  sky,
  periwinkle,
  lilac,
  orchid,
  rose,
}

/// A new card's colour: the one least [taken], ties in palette order
/// (spec 007 FR-003).
CardColor leastUsedColor(Iterable<CardColor> taken) {
  final counts = {for (final color in CardColor.values) color: 0};
  for (final color in taken) {
    counts[color] = counts[color]! + 1;
  }
  return CardColor.values.reduce(
    (best, color) => counts[color]! < counts[best]! ? color : best,
  );
}
