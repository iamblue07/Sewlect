import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/feedback/toast_presenter.dart';
import 'package:sewlect/app/shell/nav_bar_presence.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ToastHost extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final current = ref.watch(toastControllerProvider).firstOrNull;
    final navBarVisible = ref.watch(navBarPresenceProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (current != null)
          Positioned(
            left: theme.spacing.screenGutter,
            right: theme.spacing.screenGutter,
            top: current.atTop
                ? MediaQuery.paddingOf(context).top + theme.toast.screenGap
                : null,
            bottom: current.atTop
                ? null
                : MediaQuery.paddingOf(context).bottom +
                      (navBarVisible ? GlassNavBar.footprintOf(context) : 0) +
                      theme.toast.screenGap,
            child: ToastPresenter(
              key: ValueKey(current.id),
              request: current,
              onDismissed: () => ref
                  .read(toastControllerProvider.notifier)
                  .dismiss(current.id),
            ),
          ),
      ],
    );
  }
}
