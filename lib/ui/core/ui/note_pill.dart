import 'dart:async';
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_colors.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// A short message that leaves on its own; a new one replaces the one
/// showing. On iOS a frosted capsule with a symbol at the top, as the
/// system's own HUDs; elsewhere a Material snackbar at the bottom (D123).
final class Note {
  Note._(this._overlay);

  /// Read before any await, as the screen may close meanwhile.
  factory Note.of(BuildContext context) =>
      Note._(Overlay.of(context, rootOverlay: true));

  final OverlayState _overlay;

  static OverlayEntry? _showing;

  /// [failed] gives it the warning symbol on iOS instead of the tick, and
  /// [tip] a light bulb (D128).
  void show(String text, {bool failed = false, bool tip = false}) {
    _showing?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _NotePill(
        text: text,
        failed: failed,
        tip: tip,
        onDone: () {
          if (_showing != entry) return;
          entry.remove();
          _showing = null;
        },
      ),
    );
    _showing = entry;
    _overlay.insert(entry);
  }
}

class _NotePill extends StatefulWidget {
  const _NotePill({
    required this.text,
    required this.failed,
    required this.tip,
    required this.onDone,
  });

  final String text;
  final bool failed;
  final bool tip;
  final VoidCallback onDone;

  @override
  State<_NotePill> createState() => _NotePillState();
}

class _NotePillState extends State<_NotePill>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: AppMotion.fade,
  );
  late final _curve = CurvedAnimation(
    parent: _shown,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exit,
  );
  Timer? _hold;
  var _announced = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      _shown.forward().then((_) {
        _hold = Timer(AppMotion.noteShown, _leave);
      }),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_announced) return;
    _announced = true;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.text,
        Directionality.of(context),
      ),
    );
  }

  Future<void> _leave() async {
    await _shown.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _curve.dispose();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ios = theme.platform == TargetPlatform.iOS;
    final still = MediaQuery.disableAnimationsOf(context);
    final padding = MediaQuery.viewPaddingOf(context);
    // Slides in from the edge it sits at.
    final travel = ios ? -AppSpacing.s : AppSpacing.s;
    return Positioned(
      left: AppSpacing.m,
      right: AppSpacing.m,
      top: ios ? padding.top + AppSpacing.s : null,
      bottom: ios ? null : padding.bottom + AppSizes.noteBottom,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: AnimatedBuilder(
              animation: _curve,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, still ? 0 : travel * (1 - _curve.value)),
                child: child,
              ),
              child: Center(child: ios ? _capsule(theme) : _snackbar(theme)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _capsule(ThemeData theme) {
    final ink = theme.colorScheme.onSurface;
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        shadows: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSizes.noteHeight),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppDepth.noteBlur,
            sigmaY: AppDepth.noteBlur,
          ),
          child: ColoredBox(
            color: theme.colorScheme.surface.withValues(
              alpha: AppDepth.noteFill,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.noteHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.failed
                          ? CupertinoIcons.exclamationmark_circle_fill
                          : widget.tip
                          ? CupertinoIcons.lightbulb_fill
                          : CupertinoIcons.checkmark_circle_fill,
                      size: AppSizes.noteSymbol,
                      color: ink,
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Flexible(
                      child: Text(
                        widget.text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// M3's snackbar: inverse surface, extra-small corners, text at the start.
  Widget _snackbar(ThemeData theme) {
    final scheme = theme.colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.snackbarHeight,
        maxWidth: AppSizes.snackbarMaxWidth,
      ),
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.inverseSurface,
            borderRadius: const BorderRadius.all(AppRadii.snackbar),
            boxShadow: AppShadows.card,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.m - AppSpacing.xs / 2,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                widget.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onInverseSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
