import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/orb/ai_orb.dart';

class ShimmeringOrb extends StatefulWidget {
  const new({
    required this.size,
    required this.shimmering,
    this.child,
    super.key,
  });

  final double size;
  final bool shimmering;
  final Widget? child;

  @override
  State<ShimmeringOrb> createState() => _ShimmeringOrbState();
}

class _ShimmeringOrbState extends State<ShimmeringOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ShimmeringOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final motion = context.sewlectMotion;
    if (widget.shimmering && !motion.reduced) {
      _controller.duration = motion.duration(SewlectDuration.pulse);
      if (!_controller.isAnimating) {
        _controller.repeat(
          min: context.sewlect.stylist.shimmerMinOpacity,
          max: 1,
          reverse: true,
        );
      }
    } else {
      _controller
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orb = AiOrb(size: widget.size, child: widget.child);
    if (!widget.shimmering || context.sewlectMotion.reduced) {
      return orb;
    }
    return FadeTransition(opacity: _controller, child: orb);
  }
}
