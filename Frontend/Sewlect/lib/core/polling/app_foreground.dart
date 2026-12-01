import 'package:flutter/widgets.dart';

final class AppForeground extends ValueNotifier<bool> {
  new() : super(isForeground(WidgetsBinding.instance.lifecycleState)) {
    _listener = AppLifecycleListener(
      onStateChange: (state) => value = isForeground(state),
    );
  }

  late final AppLifecycleListener _listener;

  static bool isForeground(AppLifecycleState? state) => switch (state) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
  };

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }
}
