import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';
import 'package:sewlect_ui/src/molecules/rail/rail_snap_physics.dart';

class RailRow extends StatefulWidget {
  const new({
    required this.title,
    required this.tinted,
    required this.children,
    this.subtitle,
    this.priceLabel,
    this.trailing,
    this.controller,
    this.height,
    this.onOverscrollAtStart,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? priceLabel;
  final Widget? trailing;
  final bool tinted;
  final List<Widget> children;
  final ScrollController? controller;
  final double? height;
  final VoidCallback? onOverscrollAtStart;

  @override
  State<RailRow> createState() => _RailRowState();
}

class _RailRowState extends State<RailRow> {
  final GlobalKey _viewportKey = GlobalKey();
  final List<GlobalKey> _childKeys = [];
  ScrollController? _ownController;
  double _pulled = 0;
  bool _pullHandled = false;

  late final RailSnapPhysics _physics = RailSnapPhysics(
    stops: _stops,
    parent: const ClampingScrollPhysics(),
  );

  ScrollController get _controller =>
      widget.controller ?? (_ownController ??= ScrollController());

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  List<double> _stops() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      return const [];
    }
    final viewport = _viewportKey.currentContext?.findRenderObject();
    final controller = _controller;
    if (viewport is! RenderBox ||
        !viewport.attached ||
        !controller.hasClients) {
      return const [];
    }
    final spec = context.sewlect.rail;
    final pixels = controller.position.pixels;
    return [
      for (final key in _childKeys)
        if (key.currentContext?.findRenderObject() case final RenderBox box
            when box.attached && box.hasSize)
          pixels +
              box.localToGlobal(Offset.zero, ancestor: viewport).dx -
              spec.listStartPadding,
    ];
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.horizontal) {
      return false;
    }
    switch (notification) {
      case ScrollStartNotification():
        _pulled = 0;
        _pullHandled = false;
      case OverscrollNotification(:final overscroll, :final dragDetails)
          when overscroll < 0 && dragDetails != null && !_pullHandled:
        _pulled -= overscroll;
        if (_pulled >= context.sewlect.rail.menuPullThreshold) {
          _pullHandled = true;
          widget.onOverscrollAtStart?.call();
        }
      case ScrollEndNotification():
        _pulled = 0;
        _pullHandled = false;
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.rail;
    final colors = theme.colors;
    final stitch = theme.stitch;
    final subtitle = widget.subtitle;
    final priceLabel = widget.priceLabel;
    final trailing = widget.trailing;
    final children = widget.children;
    final title = Semantics(
      header: true,
      child: Text(
        widget.title,
        style: theme.text.titleSmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    final headerStart = spec.listStartPadding + spec.bubbleWidth + spec.itemGap;

    while (_childKeys.length < children.length) {
      _childKeys.add(GlobalKey());
    }
    if (_childKeys.length > children.length) {
      _childKeys.removeRange(children.length, _childKeys.length);
    }

    return SizedBox(
      height: widget.height ?? spec.rowHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.white.withValues(alpha: spec.baseOpacity),
        ),
        child: CustomPaint(
          painter: _TintPainter(
            widget.tinted
                ? colors.ice.withValues(alpha: spec.tintOpacity)
                : null,
          ),
          foregroundPainter: DashedPathPainter(
            pathFor: (size) => Path()
              ..moveTo(0, size.height - spec.seamWidth / 2)
              ..lineTo(size.width, size.height - spec.seamWidth / 2),
            color: colors.seam,
            strokeWidth: spec.seamWidth,
            dash: stitch.dash,
            gap: stitch.gap,
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: headerStart,
                end: spec.headerHorizontalPadding,
                top: spec.headerTop,
                height: spec.headerHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          if (subtitle == null)
                            Flexible(child: title)
                          else ...[
                            title,
                            SizedBox(width: spec.itemGap),
                            Expanded(
                              child: Text(
                                subtitle,
                                style: theme.text.labelMuted,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: spec.refinementChipMaxWidth,
                        ),
                        child: trailing,
                      )
                    else if (priceLabel != null)
                      Text(priceLabel, style: theme.text.labelStrong),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: spec.listTop,
                bottom: spec.listBottom,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: SingleChildScrollView(
                    key: _viewportKey,
                    controller: _controller,
                    physics: _physics,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsetsDirectional.only(
                      start: spec.listStartPadding,
                      end: spec.listStartPadding,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < children.length; i++) ...[
                          if (i > 0) SizedBox(width: spec.itemGap),
                          KeyedSubtree(key: _childKeys[i], child: children[i]),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TintPainter extends CustomPainter {
  const new(this.color);

  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final color = this.color;
    if (color != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_TintPainter oldDelegate) => oldDelegate.color != color;
}
