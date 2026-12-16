import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/l10n/generated/app_localizations.dart';
import 'package:datebook/ui/coming_up/view_models/search_view_model.dart';
import 'package:datebook/ui/core/localization/card_words.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/bar_buttons.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/face_sphere.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Search over Coming up: the field above the keyboard, the stack dimmed
/// until something is typed, then the matching cards (spec 011 story 1).
class SearchOverlay extends ConsumerWidget {
  const SearchOverlay({
    required this.onClose,
    required this.onPick,
    required this.onAdd,
    super.key,
  });

  final VoidCallback onClose;
  final ValueChanged<CardView> onPick;

  /// Add a card, with what was typed as the name (story 1.3).
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchViewModelProvider);
    final results = ref.watch(searchResultsProvider);
    final page = Theme.of(context).scaffoldBackgroundColor;
    final media = MediaQuery.of(context);
    final bottom = media.viewInsets.bottom > media.viewPadding.bottom
        ? media.viewInsets.bottom
        : media.viewPadding.bottom;

    final Widget content = query.trim().isEmpty
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: ColoredBox(
              color: page.withValues(alpha: AppDepth.searchScrim),
            ),
          )
        : Material(
            color: page,
            child: results.isEmpty
                ? _NoMatch(query: query.trim(), onAdd: onAdd)
                : _Results(results: results, onPick: onPick),
          );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.fade,
        builder: (context, t, child) => Opacity(opacity: t, child: child),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: SafeArea(bottom: false, child: content)),
              Material(
                color: page,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s),
                  child: _SearchField(onClose: onClose),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField({required this.onClose});

  final VoidCallback onClose;

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Autofocus gives way to a node that already has focus; search always
    // takes it, so the keyboard rises on the first tap.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onClose = widget.onClose;
    final strings = AppLocalizations.of(context);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return Row(
        spacing: AppSpacing.s,
        children: [
          Expanded(
            child: CupertinoSearchTextField(
              focusNode: _focus,
              placeholder: strings.searchPlaceholder,
              onChanged: viewModel.type,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          BarSymbolButton(
            label: strings.closeSearch,
            ios: CupertinoIcons.xmark,
            android: Icons.close,
            onPressed: onClose,
          ),
        ],
      );
    }
    return SearchBar(
      focusNode: _focus,
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(
        Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      side: const WidgetStatePropertyAll(BorderSide.none),
      hintText: strings.searchPlaceholder,
      onChanged: viewModel.type,
      onSubmitted: (_) => FocusScope.of(context).unfocus(),
      leading: IconButton(
        tooltip: strings.closeSearch,
        onPressed: onClose,
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.results, required this.onPick});

  final List<CardView> results;
  final ValueChanged<CardView> onPick;

  @override
  Widget build(BuildContext context) {
    final words = CardWords.of(context);
    final brightness = Theme.of(context).brightness;
    final apple = Theme.of(context).platform == TargetPlatform.iOS;
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: results.length,
      itemBuilder: (context, i) {
        final card = results[i];
        final sphere = FaceSphere(
          initials: CardWords.initials(card.names),
          photo: card.photo,
          colors: CardPalette.of(card.color).sphere(brightness),
          size: AppSizes.resultSphere,
        );
        final title = Text(words.names(card));
        final meaning = words.meaning(card);
        final line = words.searchLine(card);
        final subtitle = Text(meaning.isEmpty ? line : '$meaning · $line');
        return Semantics(
          button: true,
          label: words.sentence(card),
          excludeSemantics: true,
          child: apple
              ? CupertinoListTile(
                  leading: sphere,
                  leadingSize: AppSizes.resultSphere,
                  title: title,
                  subtitle: subtitle,
                  onTap: () => onPick(card),
                )
              : ListTile(
                  leading: sphere,
                  title: title,
                  subtitle: subtitle,
                  onTap: () => onPick(card),
                ),
        );
      },
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query, required this.onAdd});

  final String query;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s,
          children: [
            Text(
              strings.searchNoMatch(query),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              strings.searchNoMatchHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            if (theme.platform == TargetPlatform.iOS)
              CupertinoButton.tinted(
                minimumSize: const Size.square(AppSizes.barButton),
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppSizes.barButton / 2),
                ),
                onPressed: () => onAdd(query),
                child: Text(strings.searchAddName(query)),
              )
            else
              FilledButton.tonal(
                onPressed: () => onAdd(query),
                child: Text(strings.searchAddName(query)),
              ),
          ],
        ),
      ),
    );
  }
}
