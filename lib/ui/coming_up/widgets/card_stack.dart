import 'dart:async';

import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/celebration.dart';
import 'package:datebook/ui/core/ui/closing_card.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:datebook/ui/core/ui/day_actions.dart';
import 'package:datebook/ui/core/ui/deck/deck.dart';
import 'package:material_ui/material_ui.dart';

export 'package:datebook/ui/core/ui/deck/deck.dart' show moveDeck;

/// Coming up's deck of person cards, ending on the closing card.
class CardStack extends StatefulWidget {
  const CardStack({
    required this.cards,
    required this.controller,
    required this.onIndexChanged,
    this.onOpen,
    this.onAction,
    this.onCircle,
    this.phones = const {},
    this.onDayAction,
    this.riseBalloons = false,
    this.onBalloonsRise,
    super.key,
  });

  final List<CardView> cards;
  final PageController controller;

  /// The front card's index, which moves at half a page.
  final ValueChanged<int> onIndexChanged;

  final ValueChanged<CardView>? onOpen;

  /// A hold-menu action or its screen-reader action (spec 006 story 2).
  final void Function(CardView card, CardAction action)? onAction;

  /// A tap on a card's circle mark, or its screen-reader action (D109).
  final ValueChanged<CardView>? onCircle;

  /// Today's numbers by occasion id, for Call and Message (spec 012 story 4).
  final Map<String, List<DayPhone>> phones;
  final void Function(DayPhone phone, {required bool message})? onDayAction;

  /// The first card's balloons rise once today (D131).
  final bool riseBalloons;
  final VoidCallback? onBalloonsRise;

  @override
  State<CardStack> createState() => CardStackState();
}

class CardStackState extends State<CardStack> {
  final _deck = GlobalKey<DeckState<CardView>>();

  /// One per card, shared by the deck's visible and input copies (D131).
  final _replays = <String, BalloonReplay>{};

  @override
  void dispose() {
    for (final replay in _replays.values) {
      replay.dispose();
    }
    super.dispose();
  }

  /// Gathers the deck back to the first card (spec 005 story 3).
  void backToToday() => _deck.currentState?.backToToday();

  /// A touch during the riffle puts the first card in front at once.
  void interrupt() => _deck.currentState?.interrupt();

  Future<void> _day(CardView card, {required bool message}) async {
    final phone = await chooseDayPhone(
      context,
      widget.phones[card.occasionId]!,
      message: message,
    );
    if (phone != null) widget.onDayAction?.call(phone, message: message);
  }

  @override
  Widget build(BuildContext context) {
    final onAction = widget.onAction;
    final onDay = widget.onDayAction;
    bool hasDay(CardView card) =>
        onDay != null && (widget.phones[card.occasionId]?.isNotEmpty ?? false);
    return Deck<CardView>(
      key: _deck,
      items: widget.cards,
      controller: widget.controller,
      onIndexChanged: widget.onIndexChanged,
      keyOf: (card) => card.occasionId,
      cardBuilder: (context, card, look) => DateCard(
        card: card,
        depthMix: look.depthMix,
        pressed: look.pressed,
        focused: look.focused,
        sideBySide: look.sideBySide,
        scrollController: look.scrollController,
        physics: look.physics,
        onCircle: widget.onCircle == null || card.circles.isEmpty
            ? null
            : () => widget.onCircle!(card),
        onCall: hasDay(card)
            ? () => unawaited(_day(card, message: false))
            : null,
        onMessage: hasDay(card)
            ? () => unawaited(_day(card, message: true))
            : null,
        riseBalloons:
            widget.riseBalloons &&
            card.occasionId == widget.cards.first.occasionId,
        onBalloonsRise: widget.onBalloonsRise,
        balloonReplay: _replays.putIfAbsent(card.occasionId, BalloonReplay.new),
      ),
      sentence: (context, card) => CardWords.of(context).sentence(card),
      ending: ({onBackToToday}) {
        final strings = AppLocalizations.of(context);
        return ClosingCard(
          title: strings.closingTitle,
          line: strings.closingCount(widget.cards.length),
          backLabel: strings.backToToday,
          onBack: onBackToToday,
        );
      },
      heroBuilder: (card, child) =>
          CardHero(occasionId: card.occasionId, child: child),
      onOpen: widget.onOpen,
      semanticActions: onAction == null
          ? null
          : (card) {
              final strings = AppLocalizations.of(context);
              return {
                for (final action in CardAction.values)
                  if (action.enabled)
                    action.label(strings): () => onAction(card, action),
                if (widget.onCircle case final onCircle?)
                  if (card.circles.isNotEmpty)
                    strings.openCircle: () => onCircle(card),
                if (onDay != null)
                  for (final phone
                      in widget.phones[card.occasionId] ??
                          const <DayPhone>[]) ...{
                    strings.dayCallPerson(phone.name): () =>
                        onDay(phone, message: false),
                    strings.dayMessagePerson(phone.name): () =>
                        onDay(phone, message: true),
                  },
              };
            },
      menuBuilder: onAction == null
          ? null
          : (context, card, page) => CardActionsMenu(
              onSelected: (action) => onAction(card, action),
              builder: (context, {required lifted}) => page(lifted: lifted),
            ),
    );
  }
}
