# 021. A card's kind at a glance: plan

**Spec:** [spec.md](spec.md)

- `lib/ui/core/ui/kind_icon.dart`: `KindIcon` and its painter, one glyph per `OccasionKind` on a 24-unit grid, excluded from semantics.
- `CountdownPill`: the capsule, icon and text shared by the card, the editor and the stack, with a width measure so a list can share the widest.
- `DateCard`: the header's countdown becomes a `CountdownPill`; the Today pill takes the card's kind instead of a celebration shape for its icon.
- `DateStack`: the countdown becomes a `CountdownPill` at the widest pill's width across `pillsFrom` (All dates passes every month's cards); the text wraps only when it sits under the name at large text.
- `EditorHeader`: takes the draft's kind and shows the icon before the countdown.
- Tokens in `AppSizes`: `kindIcon`, `kindIconGap`, `stackKindIcon`, `stackPill*`.
- Goldens for the card and All dates are regenerated.
