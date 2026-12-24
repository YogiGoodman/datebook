# 021. A card's kind at a glance: plan

**Spec:** [spec.md](spec.md)

- `lib/ui/core/ui/kind_icon.dart`: `KindIcon`, one Fluent emoji per `OccasionKind` from `assets/kinds/`, excluded from semantics.
- `tool/avatars/generate.sh` builds `assets/kinds/` (cake, heart, sprout, sparkles; the sprout is the seedling with its soil cropped away) from the Fluent 3D sources.
- `DateCard`: the header's countdown becomes the icon and the text in a row; the Today pill takes the card's kind instead of a celebration shape for its icon.
- `DateStack`: the countdown becomes the icon and the text in a row; the text wraps only when it sits under the name at large text.
- `EditorHeader`: takes the draft's kind and shows the icon before the countdown.
- Tokens in `AppSizes`: `kindIcon`, `kindIconGap`, `stackKindIcon`, `stackKindIconGap`, `kindEmojiScale`.
- Goldens for the card and All dates are regenerated.
