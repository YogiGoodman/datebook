import 'dart:async';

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
      return GestureDetector(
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
      );
    },
  );
}
