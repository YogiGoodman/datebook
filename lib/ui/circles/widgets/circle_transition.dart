import 'package:datebook/ui/core/themes/app_motion.dart';
import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Opening a circle: the backdrop fades in while its card flies into the lid
/// as a `Hero` and the people come out under it; with Reduce Motion a 150ms
/// cross-fade (D39, D43). The iOS edge swipe and Android's predictive back
/// drive the same animation, which reverses from wherever it is (D42, D44).
Page<void> circlePage(
  BuildContext context, {
  required LocalKey key,
  required Widget child,
}) => _CirclePage(
  key: key,
  reduceMotion: MediaQuery.disableAnimationsOf(context),
  child: child,
);

class _CirclePage extends Page<void> {
  const _CirclePage({
    required super.key,
    required this.reduceMotion,
    required this.child,
  });

  final bool reduceMotion;
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _CircleRoute(this);
}

class _CircleRoute extends PageRoute<void> {
  _CircleRoute(_CirclePage page) : super(settings: page);

  _CirclePage get _page => settings as _CirclePage;

  @override
  Duration get transitionDuration =>
      _page.reduceMotion ? AppMotion.circleFade : AppMotion.expandDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  // Flutter shortens route animations twentyfold when animations are
  // reduced; D43's cross-fade keeps its 150ms.
  @override
  AnimationController createAnimationController() => AnimationController(
    duration: transitionDuration,
    reverseDuration: reverseTransitionDuration,
    debugLabel: debugLabel,
    vsync: navigator!,
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => HeroMode(enabled: !_page.reduceMotion, child: _page.child);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => BackGestures(
    child: FadeTransition(opacity: animation, child: child),
  );
}

/// The system back gestures for a route whose transition is its own.
class BackGestures extends StatefulWidget {
  const BackGestures({required this.child, super.key});

  final Widget child;

  @override
  State<BackGestures> createState() => _BackGesturesState();
}

class _BackGesturesState extends State<BackGestures>
    with WidgetsBindingObserver {
  // A fling faster than this, in logical pixels a second, pops; Cupertino's
  // back swipe uses the same.
  static const _flingVelocity = 1.0;

  TransitionRoute<dynamic>? get _route {
    final route = ModalRoute.of(context);
    return route is TransitionRoute ? route : null;
  }

  bool get _canPop {
    final route = _route;
    return route != null && route.isCurrent && route.popGestureEnabled;
  }

  bool get _android => Theme.of(context).platform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (!_android || !_canPop) return false;
    _route!.handleStartBackGesture(progress: 1 - backEvent.progress);
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      _route?.handleUpdateBackGestureProgress(progress: 1 - backEvent.progress);

  @override
  void handleCancelBackGesture() => _route?.handleCancelBackGesture();

  @override
  void handleCommitBackGesture() => _route?.handleCommitBackGesture();

  var _swiping = false;

  double get _width => context.size?.width ?? 1;

  double _sign() => Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  void _swipeStart(DragStartDetails _) {
    if (!_canPop) return;
    _swiping = true;
    _route!.handleStartBackGesture(progress: 1);
  }

  void _swipeUpdate(DragUpdateDetails details) {
    if (!_swiping) return;
    final route = _route!;
    final value = route.animation!.value - _sign() * details.delta.dx / _width;
    route.handleUpdateBackGestureProgress(progress: value.clamp(0, 1));
  }

  void _swipeEnd(DragEndDetails details) {
    if (!_swiping) return;
    _swiping = false;
    final route = _route!;
    final velocity = _sign() * details.velocity.pixelsPerSecond.dx / _width;
    final pop = velocity.abs() >= _flingVelocity
        ? velocity > 0
        : route.animation!.value < 0.5;
    pop ? route.handleCommitBackGesture() : route.handleCancelBackGesture();
  }

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform != TargetPlatform.iOS) return widget.child;
    return Stack(
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: AppSizes.iosEdgeZone,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onHorizontalDragStart: _swipeStart,
            onHorizontalDragUpdate: _swipeUpdate,
            onHorizontalDragEnd: _swipeEnd,
            onHorizontalDragCancel: () =>
                _swipeEnd(DragEndDetails(primaryVelocity: 0)),
          ),
        ),
      ],
    );
  }
}
