import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A card's column: [top], the sphere, the name and [bottom], fitted to
/// [height]. The name takes the lines it needs, never fewer than
/// [nameMinHeight] allows; past that the sphere shrinks from [sphereMax] to
/// [sphereMin] to make room, and only then is the name cut short (D87).
/// Past [height] at its smallest, the column grows, so it can scroll.
class NameRoom extends StatelessWidget {
  const NameRoom({
    required this.top,
    required this.sphere,
    required this.name,
    required this.bottom,
    required this.height,
    required this.sphereMax,
    required this.sphereMin,
    required this.nameMinHeight,
    required this.gaps,
    this.spread = true,
    super.key,
  });

  final Widget top;

  /// Builds the sphere at the size it is given.
  final Widget Function(double size) sphere;

  /// Fills the height it is given, such as a [FittedName] with fillHeight.
  final Widget name;
  final Widget bottom;
  final double height;
  final double sphereMax;
  final double sphereMin;
  final double nameMinHeight;

  /// After the top, the sphere and the name.
  final (double, double, double) gaps;

  /// Spare height goes between the parts, as `spaceBetween`; otherwise the
  /// parts are centred together.
  final bool spread;

  @override
  Widget build(BuildContext context) => _NameRoomLayout(
    height: height,
    sphereMax: sphereMax,
    sphereMin: sphereMin,
    nameMinHeight: nameMinHeight,
    gaps: gaps,
    spread: spread,
    children: [
      top,
      LayoutBuilder(builder: (context, box) => sphere(box.maxWidth)),
      name,
      bottom,
    ],
  );
}

class _NameRoomLayout extends MultiChildRenderObjectWidget {
  const _NameRoomLayout({
    required this.height,
    required this.sphereMax,
    required this.sphereMin,
    required this.nameMinHeight,
    required this.gaps,
    required this.spread,
    required super.children,
  });

  final double height;
  final double sphereMax;
  final double sphereMin;
  final double nameMinHeight;
  final (double, double, double) gaps;
  final bool spread;

  @override
  _RenderNameRoom createRenderObject(BuildContext context) => _RenderNameRoom()
    ..height = height
    ..sphereMax = sphereMax
    ..sphereMin = sphereMin
    ..nameMinHeight = nameMinHeight
    ..gaps = gaps
    ..spread = spread;

  @override
  void updateRenderObject(BuildContext context, _RenderNameRoom renderObject) =>
      renderObject
        ..height = height
        ..sphereMax = sphereMax
        ..sphereMin = sphereMin
        ..nameMinHeight = nameMinHeight
        ..gaps = gaps
        ..spread = spread;
}

class _RenderNameRoom extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  double _height = 0;
  set height(double value) => _set(_height, value, (v) => _height = v);
  double _sphereMax = 0;
  set sphereMax(double value) => _set(_sphereMax, value, (v) => _sphereMax = v);
  double _sphereMin = 0;
  set sphereMin(double value) => _set(_sphereMin, value, (v) => _sphereMin = v);
  double _nameMinHeight = 0;
  set nameMinHeight(double value) =>
      _set(_nameMinHeight, value, (v) => _nameMinHeight = v);
  (double, double, double) _gaps = (0, 0, 0);
  set gaps((double, double, double) value) =>
      _set(_gaps, value, (v) => _gaps = v);
  bool _spread = true;
  set spread(bool value) => _set(_spread, value, (v) => _spread = v);

  static const _slack = 0.5;

  void _set<T>(T old, T value, void Function(T) assign) {
    if (old == value) return;
    assign(value);
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) {
      child.parentData = _Slot();
    }
  }

  @override
  void performLayout() {
    final top = firstChild!;
    final sphere = childAfter(top)!;
    final name = childAfter(sphere)!;
    final bottom = childAfter(name)!;
    final width = constraints.maxWidth;
    final across = BoxConstraints.tightFor(width: width);
    final (afterTop, afterSphere, afterName) = _gaps;

    top.layout(across, parentUsesSize: true);
    bottom.layout(across, parentUsesSize: true);
    final fixed =
        top.size.height +
        bottom.size.height +
        afterTop +
        afterSphere +
        afterName;
    final room = _height - fixed;
    BoxConstraints nameWithin(double height) =>
        BoxConstraints(minWidth: width, maxWidth: width, maxHeight: height);
    // First as long as it likes: a name within its fewest lines keeps the
    // full sphere. Past them the sphere gives up room before the name is
    // cut short.
    name.layout(nameWithin(double.infinity), parentUsesSize: true);
    var sphereSize = _sphereMax;
    if (room.isFinite && name.size.height > _nameMinHeight + _slack) {
      name.layout(
        nameWithin(max(_nameMinHeight, room - _sphereMin)),
        parentUsesSize: true,
      );
      sphereSize = (room - name.size.height).clamp(_sphereMin, _sphereMax);
    }
    sphere.layout(BoxConstraints.tight(Size.square(sphereSize)));

    final natural = fixed + sphereSize + name.size.height;
    final total = room.isFinite && _height > natural ? _height : natural;
    final spare = total - natural;
    // As spaceBetween over the seven parts a gapped column has; centred
    // otherwise.
    final between = _spread ? spare / 3 : 0.0;
    var y = _spread ? 0.0 : spare / 2;
    void place(RenderBox child, double x, double height, double gap) {
      (child.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
        x,
        y,
      );
      y += height + gap + between;
    }

    place(top, 0, top.size.height, afterTop);
    place(sphere, (width - sphereSize) / 2, sphereSize, afterSphere);
    place(name, 0, name.size.height, afterName);
    place(bottom, 0, bottom.size.height, 0);
    size = constraints.constrain(Size(width, total));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

class _Slot extends ContainerBoxParentData<RenderBox> {}
