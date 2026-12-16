import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/ui/card_actions.dart';
import 'package:datebook/ui/core/ui/card_hero.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/closing_card.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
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
    super.key,
  });

  final List<CardView> cards;
  final PageController controller;

  /// The front card's index, which moves at half a page.
  final ValueChanged<int> onIndexChanged;

  final ValueChanged<CardView>? onOpen;

  /// A hold-menu action or its screen-reader action (spec 006 story 2).
  final void Function(CardView card, CardAction action)? onAction;

  @override
  State<CardStack> createState() => CardStackState();
}

class CardStackState extends State<CardStack> {
  final _deck = GlobalKey<DeckState<CardView>>();

  /// Gathers the deck back to the first card (spec 005 story 3).
  void backToToday() => _deck.currentState?.backToToday();

  /// A touch during the riffle puts the first card in front at once.
  void interrupt() => _deck.currentState?.interrupt();

  @override
  Widget build(BuildContext context) {
    final onAction = widget.onAction;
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
      ),
      sentence: (context, card) => CardWords.of(context).sentence(card),
      ending: ({onBackToToday}) =>
          ClosingCard(count: widget.cards.length, onBackToToday: onBackToToday),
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
