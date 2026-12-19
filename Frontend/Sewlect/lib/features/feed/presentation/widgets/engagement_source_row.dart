import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The row under a feed card's pictures: `leading` (the engagement bar) at the
/// start and `trailing` (the source chip) at the end, centred on each other.
///
/// When the two don't fit side by side (large text), `trailing` goes under
/// `leading`, still at the end, and is never cut. An `OverflowBar` can't do
/// that: its overflow alignment moves every child, not only the second.
class EngagementSourceRow extends MultiChildRenderObjectWidget {
  new({
    required Widget leading,
    required Widget trailing,
    required this.spacing,
    required this.runSpacing,
    super.key,
  }) : super(children: [leading, trailing]);

  /// The least space between the two when they share the row.
  final double spacing;

  /// The space between the two when they are stacked.
  final double runSpacing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderEngagementSourceRow(
        spacing: spacing,
        runSpacing: runSpacing,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderEngagementSourceRow renderObject,
  ) {
    renderObject.update(
      spacing: spacing,
      runSpacing: runSpacing,
      textDirection: Directionality.of(context),
    );
  }
}

final class EngagementSourceRowParentData
    extends ContainerBoxParentData<RenderBox>;

final class RenderEngagementSourceRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, EngagementSourceRowParentData>,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          EngagementSourceRowParentData
        > {
  new({
    required this.spacing,
    required this.runSpacing,
    required this.textDirection,
  });

  double spacing;
  double runSpacing;
  TextDirection textDirection;

  void update({
    required double spacing,
    required double runSpacing,
    required TextDirection textDirection,
  }) {
    if (this.spacing == spacing &&
        this.runSpacing == runSpacing &&
        this.textDirection == textDirection) {
      return;
    }
    this.spacing = spacing;
    this.runSpacing = runSpacing;
    this.textDirection = textDirection;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! EngagementSourceRowParentData) {
      child.parentData = EngagementSourceRowParentData();
    }
  }

  RenderBox get _leading => firstChild!;
  RenderBox get _trailing => childAfter(firstChild!)!;

  /// Where each child goes, and the size of the row, for `width` to spare.
  ({Size size, Offset leading, Offset trailing}) _arrange(
    Size leading,
    Size trailing,
    double width,
  ) {
    final rtl = textDirection == TextDirection.rtl;
    double start(Size child) => rtl ? width - child.width : 0;
    double end(Size child) => rtl ? 0 : width - child.width;

    if (leading.width + spacing + trailing.width <= width) {
      final height = math.max(leading.height, trailing.height);
      return (
        size: Size(width, height),
        leading: Offset(start(leading), (height - leading.height) / 2),
        trailing: Offset(end(trailing), (height - trailing.height) / 2),
      );
    }
    return (
      size: Size(width, leading.height + runSpacing + trailing.height),
      leading: Offset(start(leading), 0),
      trailing: Offset(end(trailing), leading.height + runSpacing),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final loose = constraints.loosen();
    final arranged = _arrange(
      _leading.getDryLayout(loose),
      _trailing.getDryLayout(loose),
      constraints.maxWidth,
    );
    return constraints.constrain(arranged.size);
  }

  @override
  void performLayout() {
    final loose = constraints.loosen();
    _leading.layout(loose, parentUsesSize: true);
    _trailing.layout(loose, parentUsesSize: true);
    final arranged = _arrange(
      _leading.size,
      _trailing.size,
      constraints.maxWidth,
    );
    (_leading.parentData! as EngagementSourceRowParentData).offset =
        arranged.leading;
    (_trailing.parentData! as EngagementSourceRowParentData).offset =
        arranged.trailing;
    size = constraints.constrain(arranged.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
