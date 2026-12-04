import 'dart:async';

import 'package:flutter/widgets.dart';

class PollingVisibility extends StatefulWidget {
  const new({
    required this.subject,
    required this.onVisibility,
    required this.child,
    super.key,
  });

  final Object subject;
  final ValueChanged<bool> onVisibility;
  final Widget child;

  @override
  State<PollingVisibility> createState() => _PollingVisibilityState();
}

class _PollingVisibilityState extends State<PollingVisibility> {
  (Object, bool)? _told;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tell();
  }

  @override
  void didUpdateWidget(PollingVisibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tell();
  }

  void _tell() {
    final next = (widget.subject, TickerMode.valuesOf(context).enabled);
    if (next == _told) {
      return;
    }
    _told = next;
    final (_, visible) = next;
    scheduleMicrotask(() {
      if (mounted) {
        widget.onVisibility(visible);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
