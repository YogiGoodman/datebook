# 021. A card's kind at a glance: plan

**Spec:** [spec.md](spec.md)

- `lib/ui/core/ui/kind_icon.dart`: `KindIcon` and its painter, one glyph per `OccasionKind` on a 24-unit grid, excluded from semantics.
- `DateCard`: the header's countdown becomes the icon and the text in a row; the Today pill takes the card's kind instead of a celebration shape for its icon.
- `DateStack`: the countdown becomes a capsule (the circle mark's fill) holding the icon and the text; the text is flexible only when it sits under the name at large text.
- `EditorHeader`: takes the draft's kind and shows the icon before the countdown.
- Tokens in `AppSizes`: `kindIcon`, `kindIconGap`, `stackKindIcon`, `stackPill*`.
- Goldens for the card and All dates are regenerated.
