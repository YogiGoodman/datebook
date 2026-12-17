import 'dart:async';

import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// A short message in a small pill near the bottom, centred, that leaves on
/// its own; a new one replaces the one showing (D123).
final class Note {
  Note._(this._overlay);

  /// Read before any await, as the screen may close meanwhile.
  factory Note.of(BuildContext context) =>
      Note._(Overlay.of(context, rootOverlay: true));

  final OverlayState _overlay;

  static OverlayEntry? _showing;

  void show(String text) {
    _showing?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _NotePill(
        text: text,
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
  const _NotePill({required this.text, required this.onDone});

  final String text;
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
    final scheme = theme.colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    return Positioned(
      left: AppSpacing.l,
      right: AppSpacing.l,
      bottom: MediaQuery.viewPaddingOf(context).bottom + AppSizes.noteBottom,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: AnimatedBuilder(
              animation: _curve,
              builder: (context, child) => Transform.translate(
                offset: Offset(
                  0,
                  still ? 0 : AppSpacing.s * (1 - _curve.value),
                ),
                child: child,
              ),
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.inverseSurface,
                    shape: const StadiumBorder(),
                    shadows: AppShadows.card,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.m + AppSpacing.xs,
                      vertical: AppSpacing.s + AppSpacing.xs / 2,
                    ),
                    child: Text(
                      widget.text,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
