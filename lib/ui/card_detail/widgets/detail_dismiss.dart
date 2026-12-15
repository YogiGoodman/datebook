import 'dart:async';
import 'dart:math';

import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Swipe down to close: the page follows the finger and shrinks a little,
/// then closes past [AppSizes.dismissFraction] or on a downward fling, or
/// springs back (story 1.2).
class DetailDismiss extends StatefulWidget {
  const DetailDismiss({
    required this.onDismiss,
    required this.child,
    super.key,
  });

  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<DetailDismiss> createState() => _DetailDismissState();
}

class _DetailDismissState extends State<DetailDismiss>
    with SingleTickerProviderStateMixin {
  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: AppMotion.returnDuration,
  )..addListener(_onBack);
  var _offset = 0.0;
  var _from = 0.0;
  var _dismissed = false;

  void _onBack() => setState(() => _offset = _from * (1 - _back.value));

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails details) {
    if (_dismissed) return;
    _back.stop();
    setState(() => _offset = (_offset + details.delta.dy).clamp(0, 1e9));
  }

  void _end(DragEndDetails details, double height) {
    if (_dismissed) return;
    final fling = (details.primaryVelocity ?? 0) > kMinFlingVelocity;
    if (fling || _offset > height * AppSizes.dismissFraction) {
      _dismissed = true;
      widget.onDismiss();
      return;
    }
    _from = _offset;
    _back.value = 0;
    unawaited(_back.animateTo(1, curve: AppMotion.returnCurve));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = box.maxHeight;
      final progress = height == 0 ? 0.0 : (_offset / height).clamp(0.0, 1.0);
      return NotificationListener<ScrollNotification>(
        onNotification: (notification) => _onScroll(notification, height),
        child: GestureDetector(
          onVerticalDragUpdate: _update,
          onVerticalDragEnd: (details) => _end(details, height),
          child: Transform.translate(
            offset: Offset(0, _offset),
            child: Transform.scale(
              scale: 1 - progress * AppMotion.dismissShrink,
              alignment: Alignment.topCenter,
              child: widget.child,
            ),
          ),
        ),
      );
    },
  );

  /// A pull past the top of the detail's scroll view moves the page.
  bool _onScroll(ScrollNotification notification, double height) {
    if (notification.metrics.axis != Axis.vertical) return false;
    switch (notification) {
      case OverscrollNotification(:final overscroll, :final dragDetails?)
          when overscroll < 0:
        _update(
          DragUpdateDetails(
            globalPosition: dragDetails.globalPosition,
            delta: Offset(0, -overscroll),
            primaryDelta: -overscroll,
          ),
        );
      case ScrollUpdateNotification(:final scrollDelta?, dragDetails: _?)
          when _offset > 0 && scrollDelta > 0:
        // Pushing back up takes the page back before the list scrolls.
        setState(() => _offset = max(0, _offset - scrollDelta));
      case ScrollEndNotification(:final dragDetails) when _offset > 0:
        _end(dragDetails ?? DragEndDetails(), height);
      default:
    }
    return false;
  }
}

/// The platform's scrolling, except that the top never bounces: a pull
/// there is handed to [DetailDismiss], as a sheet does.
class DetailScrollPhysics extends ScrollPhysics {
  const DetailScrollPhysics({super.parent});

  @override
  DetailScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      DetailScrollPhysics(parent: buildParent(ancestor));

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    final top = position.minScrollExtent;
    if (value < position.pixels && position.pixels <= top) {
      return value - position.pixels;
    }
    if (value < top && top < position.pixels) return value - top;
    return super.applyBoundaryConditions(position, value);
  }
}
