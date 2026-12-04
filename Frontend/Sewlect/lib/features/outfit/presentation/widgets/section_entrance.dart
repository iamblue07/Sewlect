import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SectionEntrance extends StatefulWidget {
  const new({required this.order, required this.child, super.key});

  final int order;
  final Widget child;

  @override
  State<SectionEntrance> createState() => _SectionEntranceState();
}

class _SectionEntranceState extends State<SectionEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late Animation<double> _progress = _controller;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final motion = context.sewlectMotion;
    if (motion.reduced) {
      _controller.value = 1;
      return;
    }
    final delay = motion.duration(SewlectDuration.short) * widget.order;
    final total = delay + motion.duration(SewlectDuration.long);
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: motion.curve,
      ),
    );
    _controller
      ..duration = total
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rise = context.sewlect.look.sectionRise;
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (1 - _progress.value) * rise),
        child: child,
      ),
      child: FadeTransition(opacity: _progress, child: widget.child),
    );
  }
}
