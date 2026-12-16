import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datebook/ui/core/themes/app_haptics.dart';
import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A pull down on the stack opens search once it passes
/// [AppSizes.pullToSearch], with one tap of haptics as it does (spec 011
/// story 1.1). A card whose content scrolls pulls only from its top.
class PullToSearch extends StatefulWidget {
  const PullToSearch({required this.onPull, required this.child, super.key});

  final VoidCallback onPull;
  final Widget child;

  @override
  State<PullToSearch> createState() => _PullToSearchState();
}

class _PullToSearchState extends State<PullToSearch>
    with SingleTickerProviderStateMixin {
  late final _back = AnimationController(
    vsync: this,
    duration: AppMotion.returnDuration,
  )..addListener(_settle);
  var _pull = 0.0;
  var _from = 0.0;

  bool get _past => _pull >= AppSizes.pullToSearch;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _settle() => setState(
    () => _pull = _from * (1 - AppMotion.returnCurve.transform(_back.value)),
  );

  void _set(double pull) {
    final wasPast = _past;
    _back.stop();
    setState(() => _pull = pull < 0 ? 0 : pull);
    if (_past && !wasPast) unawaited(AppHaptics.threshold());
  }

  void _end() {
    if (_pull == 0) return;
    if (_past) widget.onPull();
    _from = _pull;
    unawaited(_back.forward(from: 0));
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    switch (notification) {
      case OverscrollNotification(:final overscroll, dragDetails: _?)
          when overscroll < 0 || _pull > 0:
        _set(_pull - overscroll);
      case ScrollUpdateNotification(:final metrics, dragDetails: _?)
          when metrics.pixels < metrics.minScrollExtent:
        _set(metrics.minScrollExtent - metrics.pixels);
      case ScrollEndNotification():
        _end();
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_pull / AppSizes.pullToSearch).clamp(0.0, 1.0);
    final shift = progress * AppSizes.pullToSearch / 2;
    final apple = Theme.of(context).platform == TargetPlatform.iOS;
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.delta.dy > 0 || _pull > 0) _set(_pull + details.delta.dy);
      },
      onVerticalDragEnd: (_) => _end(),
      onVerticalDragCancel: _end,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(offset: Offset(0, shift), child: widget.child),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: progress,
                    child: Icon(
                      apple ? CupertinoIcons.search : Icons.search,
                      size: AppSizes.barSymbol,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
