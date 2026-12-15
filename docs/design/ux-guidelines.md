# UX guidelines

The [UX decision log](../reference/ux-decision-log.md) holds the full reasoning, journeys and sources. This page is the working summary: the rules every screen follows and the checklist a screen must pass before it's done. If the two disagree, the decision log wins and this page gets fixed. The [screens overview](../reference/images/journeys-overview.png) shows the designed screens for each journey.

## The six rules

From the [decision log's principles](../reference/ux-decision-log.md#principles):

1. **One thing per screen.** One card, one circle or one task at a time. No lists, tabs or dashboards.
2. **Content first, controls last.** The card is content: no glass, no gloss, no buttons except on the day itself.
3. **Quiet by default.** At most one notification a month, and haptics only at moments of commitment.
4. **Accessible by default.** WCAG AA contrast, 200% text, screen readers, Reduce Motion and a non-swipe alternative for every swipe.
5. **Familiar gestures mean familiar things.** Swipe moves through cards, tap opens one, long press shows options. System edge gestures always win.
6. **Every value is a token, and every token is logged.**

## Less is better

- Required fields are a name and a date. Everything else has a default: Birthday, a picked colour, No circle, no year ([D52](../reference/ux-decision-log.md#decision-log)).
- Any main task takes four taps or fewer, not counting typing a name or ticking people ([D53](../reference/ux-decision-log.md#decision-log)).
- Circles are optional everywhere. No step needs one ([D49](../reference/ux-decision-log.md#decision-log)).
- No setting exists unless a spec needs it.

## Accessibility

Target: [WCAG 2.2](https://www.w3.org/TR/WCAG22/) level AA, plus Apple's and Android's own accessibility guidance.

- **Contrast.** Text 4.5:1, large text and meaningful graphics 3:1, in light and dark ([D04](../reference/ux-decision-log.md#decision-log), [D05](../reference/ux-decision-log.md#decision-log), [D75](../reference/ux-decision-log.md#decision-log)).
- **Text size.** Everything scales to 200%, including Android 14's nonlinear scaling. Names wrap between words and long words shrink; the sphere shrinks; a card's name ends in an ellipsis only when it doesn't fit even beside the smallest sphere, and nothing else is clipped ([D87](../reference/ux-decision-log.md#decision-log)). Card content scrolls at accessibility sizes ([D03](../reference/ux-decision-log.md#decision-log), [D73](../reference/ux-decision-log.md#decision-log)).
- **Targets.** 48 × 48 with 8 between ([D17](../reference/ux-decision-log.md#decision-log)).
- **Screen readers.** One element per card, read as a sentence ("Mum, turns 60, Thursday 10 December, in 3 days, Family"), with custom actions Next card, Previous card and Open. Every icon button has a label. Disabled buttons are announced as dimmed.
- **No gesture-only features.** Page dots and screen reader actions do everything a swipe does ([D28](../reference/ux-decision-log.md#decision-log)).
- **Reduce Motion.** Movement becomes 150ms cross-fades; the first-run hint and the riffle don't play ([D23](../reference/ux-decision-log.md#decision-log)).
- **Focus.** Keyboard, Switch Control and TalkBack focus shows a 3pt ink ring 4pt outside the card.
- **Colour is never the only signal** ([D61](../reference/ux-decision-log.md#decision-log)).

## Responsiveness

- Layout comes from the window size class and safe areas, never the device (C10, [D15](../reference/ux-decision-log.md#decision-log)).
- The card is sized from the safe area: width minus 28pt margins, capped at 430pt and centred on tablets and foldables, in any orientation ([D73](../reference/ux-decision-log.md#decision-log), [D74](../reference/ux-decision-log.md#decision-log)).
- iPhone runs in portrait. iPad, the Mac and large Android screens support every orientation and multitasking size.
- Android draws edge to edge (enforced at API 36); every screen insets its content and is tested with three-button and gesture navigation ([D14](../reference/ux-decision-log.md#decision-log)).
- The keyboard never resizes the layout; the card moves by the keyboard's height ([D31](../reference/ux-decision-log.md#decision-log)).

## Localisation

- Every string is an ARB message (C9). Sentences are whole messages with placeholders.
- Dates, times, numbers and lists follow the [date and time guide](../guides/date-and-time.md#locale-and-formatting).
- Layouts work right to left: use `EdgeInsetsDirectional` and `AlignmentDirectional`, and test one screen per feature with a right-to-left locale.
- Copy has room to grow: German and Finnish run about 30% longer than English, so nothing depends on English text width.

## Copy

- Plain, warm and short. No emoji, no exclamation marks, no promotion ([notifications](../reference/ux-decision-log.md#notifications)).
- "In memory" dates never show an age or celebratory words ([D70](../reference/ux-decision-log.md#decision-log)).
- Errors say what happened and what to do next, in one sentence.
- Permission prompts come at the moment of use, after one sentence of explanation ([D32](../reference/ux-decision-log.md#decision-log), [D35](../reference/ux-decision-log.md#decision-log)).

## Screen checklist

A screen is done when every box is ticked. Pull requests that add or change a screen copy this list.

- [ ] Matches its spec's acceptance scenarios, and each has a test.
- [ ] Every value comes from a token; every string from an ARB message.
- [ ] Light, dark and Increase Contrast checked.
- [ ] 200% text on the smallest supported phone: nothing clipped, nothing overflowing.
- [ ] Screen reader reads every element in a sensible order, with labels and actions.
- [ ] Every swipe has a tap alternative.
- [ ] Reduce Motion replaces movement with fades.
- [ ] Compact, medium and expanded windows, portrait and landscape where allowed.
- [ ] Android with three-button and gesture navigation; iOS with the back swipe.
- [ ] Empty, loading and error states designed and tested.
- [ ] One right-to-left locale renders correctly.
