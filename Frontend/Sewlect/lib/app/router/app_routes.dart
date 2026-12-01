import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/launch/launch_page.dart';
import 'package:sewlect/app/shell/app_shell.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect/features/stylist/stylist.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

part 'app_routes.g.dart';

@TypedGoRoute<LaunchRoute>(path: '/launch')
class LaunchRoute extends GoRouteData with $LaunchRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => const LaunchPage();
}

@TypedGoRoute<SignInRoute>(path: '/sign-in')
class SignInRoute extends GoRouteData with $SignInRoute {
  const new();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => _crossFade(
    context,
    state,
    AuthPage(
      mode: AuthMode.signIn,
      onSwitchMode: () => const CreateAccountRoute().go(context),
    ),
  );
}

@TypedGoRoute<CreateAccountRoute>(path: '/create-account')
class CreateAccountRoute extends GoRouteData with $CreateAccountRoute {
  const new();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => _crossFade(
    context,
    state,
    AuthPage(
      mode: AuthMode.createAccount,
      onSwitchMode: () => const SignInRoute().go(context),
    ),
  );
}

@TypedGoRoute<OnboardingRoute>(path: '/onboarding')
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const new();

  static String locationOf(OnboardingStep step) => switch (step) {
    OnboardingStep.profile => const OnboardingProfileRoute().location,
    OnboardingStep.style => const OnboardingStyleRoute().location,
  };

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      const OnboardingProfileRoute().location;
}

@TypedGoRoute<OnboardingProfileRoute>(path: '/onboarding/profile')
class OnboardingProfileRoute extends GoRouteData with $OnboardingProfileRoute {
  const new();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => _crossFade(
    context,
    state,
    OnboardingProfilePage(
      onContinue: () => const OnboardingStyleRoute().go(context),
    ),
  );
}

@TypedGoRoute<OnboardingStyleRoute>(path: '/onboarding/style')
class OnboardingStyleRoute extends GoRouteData with $OnboardingStyleRoute {
  const new();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => _crossFade(
    context,
    state,
    OnboardingStylePage(
      onBack: () => const OnboardingProfileRoute().go(context),
    ),
  );
}

Page<void> _crossFade(BuildContext context, GoRouterState state, Widget child) {
  final duration = context.sewlectMotion.duration(SewlectDuration.medium);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
    child: child,
  );
}

@TypedStatefulShellRoute<AppShellRoute>(
  branches: [
    TypedStatefulShellBranch<FeedBranch>(
      routes: [TypedGoRoute<FeedRoute>(path: '/feed')],
    ),
    TypedStatefulShellBranch<StylistBranch>(
      routes: [TypedGoRoute<StylistRoute>(path: '/stylist')],
    ),
    TypedStatefulShellBranch<SavedBranch>(
      routes: [TypedGoRoute<SavedRoute>(path: '/saved')],
    ),
    TypedStatefulShellBranch<ProfileBranch>(
      routes: [TypedGoRoute<ProfileRoute>(path: '/profile')],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const new();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppShell(navigationShell: navigationShell);
  }
}

class FeedBranch extends StatefulShellBranchData {
  const new();
}

class StylistBranch extends StatefulShellBranchData {
  const new();
}

class SavedBranch extends StatefulShellBranchData {
  const new();
}

class ProfileBranch extends StatefulShellBranchData {
  const new();
}

class FeedRoute extends GoRouteData with $FeedRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => const FeedPage();
}

class StylistRoute extends GoRouteData with $StylistRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const StylistPage();
}

class SavedRoute extends GoRouteData with $SavedRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SavedPage();
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfilePage();
}
