import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/app/router/app_routes.dart';
import 'package:sewlect/app/router/launch_policy.dart';
import 'package:sewlect/app/router/launch_refresh.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = LaunchRefresh();
  ref
    ..listen(sessionControllerProvider, (_, _) => refresh.notify())
    ..listen(currentAccountProvider, (_, _) => refresh.notify());
  final router = GoRouter(
    initialLocation: const LaunchRoute().location,
    refreshListenable: refresh,
    routes: $appRoutes,
    redirect: (context, state) => LaunchPolicy.redirect(
      session: ref.read(sessionControllerProvider),
      account: ref.read(currentAccountProvider),
      location: state.uri.path,
    ),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}
