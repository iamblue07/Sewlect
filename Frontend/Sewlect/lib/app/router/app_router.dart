import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/app/router/app_routes.dart';
import 'package:sewlect/app/router/launch_policy.dart';
import 'package:sewlect/app/router/launch_refresh.dart';
import 'package:sewlect/app/router/outfit_link_observer.dart';
import 'package:sewlect/app/router/pending_link.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = LaunchRefresh();
  final pending = ref.read(pendingLinkProvider);
  final router = GoRouter(
    initialLocation: const LaunchRoute().location,
    refreshListenable: refresh,
    routes: $appRoutes,
    redirect: (context, state) => LaunchPolicy.redirect(
      session: ref.read(sessionControllerProvider),
      account: ref.read(currentAccountProvider),
      location: state.uri.path,
      pending: pending,
    ),
  );
  ref
    ..listen(sessionControllerProvider, (previous, next) {
      if (previous is SessionSignedIn) {
        if (next case SessionSignedOut(:final reason)) {
          pending.clear();
          if (reason == SignedOutReason.expired) {
            pending.remember(router.state.uri.path);
          }
        }
      }
      refresh.notify();
    })
    ..listen(currentAccountProvider, (_, _) => refresh.notify());
  final links = OutfitLinkObserver(
    router: router,
    pending: pending,
    isReady: () => LaunchPolicy.isReady(
      session: ref.read(sessionControllerProvider),
      account: ref.read(currentAccountProvider),
    ),
  );
  WidgetsBinding.instance.addObserver(links);
  ref.onDispose(() {
    WidgetsBinding.instance.removeObserver(links);
    router.dispose();
    refresh.dispose();
  });
  return router;
}
