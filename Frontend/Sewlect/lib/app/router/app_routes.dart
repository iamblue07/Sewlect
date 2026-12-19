import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/launch/launch_page.dart';
import 'package:sewlect/app/shell/app_shell.dart';
import 'package:sewlect/app/shell/app_tab.dart';
import 'package:sewlect/app/shell/selected_tab_scope.dart';
import 'package:sewlect/features/admin/admin.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/stylist/stylist.dart';
import 'package:sewlect/features/tryon/tryon.dart';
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

@TypedGoRoute<OutfitRoute>(path: '/o/:outfitId')
class OutfitRoute extends GoRouteData with $OutfitRoute {
  const new(this.outfitId, {this.$extra});

  final String outfitId;
  final Outfit? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return _BackToFeed(
      builder: (onBack) => OutfitOverviewPage(
        outfitId: outfitId,
        outfit: $extra,
        onBack: onBack,
        onAdjust: (outfit) => unawaited(
          router.push(
            OutfitAdjustRoute(outfit.outfitId).location,
            extra: outfit,
          ),
        ),
      ),
    );
  }
}

@TypedGoRoute<OutfitAdjustRoute>(path: '/o/:outfitId/adjust')
class OutfitAdjustRoute extends GoRouteData with $OutfitAdjustRoute {
  const new(this.outfitId, {this.$extra});

  final String outfitId;
  final Outfit? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return _BackToFeed(
      builder: (onBack) => OutfitPage(
        outfitId: outfitId,
        outfit: $extra,
        onBack: onBack,
        onReplace: (outfit, {onlyFrom}) {
          final current = router.state.uri.path;
          if (onlyFrom != null &&
              current != OutfitAdjustRoute(onlyFrom).location) {
            return;
          }
          unawaited(
            router.pushReplacement(
              OutfitAdjustRoute(outfit.outfitId).location,
              extra: outfit,
            ),
          );
        },
      ),
    );
  }
}

@TypedGoRoute<TryonViewerRoute>(path: '/profile/try-ons/:id')
class TryonViewerRoute extends GoRouteData with $TryonViewerRoute {
  const new(this.id, {this.$extra});

  final String id;
  final TryonSummary? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return Consumer(
      builder: (context, ref, _) => TryonViewerPage(
        id: id,
        summary: $extra,
        onBack: () => router.canPop()
            ? router.pop()
            : router.go(const ProfileRoute().location),
        onViewOutfit: (outfitId) =>
            unawaited(router.push(OutfitRoute(outfitId).location)),
        shareMessage: (outfitId, l10n) =>
            ref.read(outfitSharerProvider).messageFor(outfitId, l10n),
      ),
    );
  }
}

/// Leaves an admin page: back to where the admin came from, else the console
/// home.
void _adminBack(GoRouter router, {required String fallback}) =>
    router.canPop() ? router.pop() : router.go(fallback);

@TypedGoRoute<AdminRoute>(path: '/admin')
class AdminRoute extends GoRouteData with $AdminRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return AdminConsolePage(
      onBack: () =>
          _adminBack(router, fallback: const SettingsRoute().location),
      onOpenJob: (id) => unawaited(AdminJobRoute(id).push(context)),
      onOpenHistory: (section) =>
          unawaited(AdminJobsRoute(types: section.wireTypes).push(context)),
      onOpenAudit: () => unawaited(const AdminAuditRoute().push(context)),
    );
  }
}

/// The full history of one section, named by its job types.
@TypedGoRoute<AdminJobsRoute>(path: '/admin/jobs')
class AdminJobsRoute extends GoRouteData with $AdminJobsRoute {
  const new({this.types});

  final String? types;

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      AdminSection.fromWireTypes(types) == null
      ? const AdminRoute().location
      : null;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return AdminJobsPage(
      section: AdminSection.fromWireTypes(types)!,
      onBack: () => _adminBack(router, fallback: const AdminRoute().location),
      onOpenJob: (id) => unawaited(AdminJobRoute(id).push(context)),
    );
  }
}

@TypedGoRoute<AdminJobRoute>(path: '/admin/jobs/:id')
class AdminJobRoute extends GoRouteData with $AdminJobRoute {
  const new(this.id);

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return AdminJobPage(
      key: ValueKey(id),
      jobId: id,
      onBack: () => _adminBack(router, fallback: const AdminRoute().location),
    );
  }
}

/// The models moved into the console's sections; old links land there.
@TypedGoRoute<AdminModelsRoute>(path: '/admin/models')
class AdminModelsRoute extends GoRouteData with $AdminModelsRoute {
  const new();

  @override
  String redirect(BuildContext context, GoRouterState state) =>
      const AdminRoute().location;
}

@TypedGoRoute<AdminAuditRoute>(path: '/admin/audit')
class AdminAuditRoute extends GoRouteData with $AdminAuditRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return AdminAuditPage(
      onBack: () => _adminBack(router, fallback: const AdminRoute().location),
      onOpenJob: (id) => unawaited(AdminJobRoute(id).push(context)),
    );
  }
}

class _BackToFeed extends StatelessWidget {
  const new({required this.builder});

  final Widget Function(VoidCallback onBack) builder;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    void toFeed() => router.go(const FeedRoute().location);
    return PopScope<Object?>(
      canPop: !(ModalRoute.of(context)?.isFirst ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          toFeed();
        }
      },
      child: builder(() => router.canPop() ? router.pop() : toFeed()),
    );
  }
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
      routes: [
        TypedGoRoute<StylistRoute>(path: '/stylist'),
        TypedGoRoute<StylistHistoryRoute>(path: '/stylist/history'),
        TypedGoRoute<StylistChatRoute>(path: '/stylist/c/:conversationId'),
        TypedGoRoute<StylistResultsRoute>(
          path: '/stylist/c/:conversationId/results',
        ),
      ],
    ),
    TypedStatefulShellBranch<SavedBranch>(
      routes: [TypedGoRoute<SavedRoute>(path: '/saved')],
    ),
    TypedStatefulShellBranch<ProfileBranch>(
      routes: [
        TypedGoRoute<ProfileRoute>(path: '/profile'),
        TypedGoRoute<AvatarCropRoute>(path: '/profile/avatar'),
        TypedGoRoute<TryonHistoryRoute>(path: '/profile/try-ons'),
        TypedGoRoute<ProfileEditRoute>(path: '/profile/edit/:section'),
        TypedGoRoute<SettingsRoute>(path: '/profile/settings'),
        TypedGoRoute<ChangePasswordRoute>(path: '/profile/settings/password'),
      ],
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
  Widget build(BuildContext context, GoRouterState state) => FeedPage(
    onOpenOutfit: (outfit) =>
        unawaited(OutfitRoute(outfit.outfitId, $extra: outfit).push(context)),
    seasonAction: const SeasonToggleChip(),
    accountAction: AccountAvatarButton(
      onPressed: () => const ProfileRoute().go(context),
    ),
  );
}

class StylistRoute extends GoRouteData with $StylistRoute {
  const new({this.fresh = false, this.draft});

  final bool fresh;
  final String? draft;

  @override
  Widget build(BuildContext context, GoRouterState state) => StylistPage(
    key: ValueKey(state.uri.toString()),
    fresh: fresh,
    draft: draft,
    onOpenChat: (id) => StylistChatRoute(id).go(context),
    onOpenHistory: () => unawaited(const StylistHistoryRoute().push(context)),
    onNewChat: ({draft}) => _newStylistChat(context, draft),
    onOpenResults: (id) => unawaited(StylistResultsRoute(id).push(context)),
  );
}

class StylistChatRoute extends GoRouteData with $StylistChatRoute {
  const new(this.conversationId);

  final String conversationId;

  @override
  Widget build(BuildContext context, GoRouterState state) => StylistChatPage(
    key: ValueKey(conversationId),
    conversationId: conversationId,
    onOpenChat: (id) => StylistChatRoute(id).go(context),
    onOpenHistory: () => unawaited(const StylistHistoryRoute().push(context)),
    onNewChat: ({draft}) => _newStylistChat(context, draft),
    onOpenResults: (id) => unawaited(StylistResultsRoute(id).push(context)),
  );
}

class StylistResultsRoute extends GoRouteData with $StylistResultsRoute {
  const new(this.conversationId);

  final String conversationId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return StylistResultsPage(
      conversationId: conversationId,
      onBack: () => router.canPop()
          ? router.pop()
          : router.go(StylistChatRoute(conversationId).location),
      onOpenOutfit: (outfit) =>
          unawaited(OutfitRoute(outfit.outfitId, $extra: outfit).push(context)),
      onStartNew: ({draft}) => _newStylistChat(context, draft),
    );
  }
}

class StylistHistoryRoute extends GoRouteData with $StylistHistoryRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return StylistHistoryPage(
      onBack: () => router.canPop()
          ? router.pop()
          : router.go(const StylistRoute().location),
      onOpenChat: (id) => StylistChatRoute(id).go(context),
      onStartChat: () => _newStylistChat(context, null),
    );
  }
}

void _newStylistChat(BuildContext context, String? draft) =>
    StylistRoute(fresh: true, draft: draft).go(context);

class SavedRoute extends GoRouteData with $SavedRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => Builder(
    builder: (context) => SavedPage(
      selected: SelectedTabScope.maybeOf(context) == AppTab.saved,
      onOpenOutfit: (outfit) =>
          unawaited(OutfitRoute(outfit.outfitId, $extra: outfit).push(context)),
      onBrowseFeed: () => const FeedRoute().go(context),
    ),
  );
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => Builder(
    builder: (context) {
      final selected = SelectedTabScope.maybeOf(context) == AppTab.profile;
      return ProfilePage(
        selected: selected,
        tryons: TryonHistoryStrip(
          selected: selected,
          onSeeAll: () => unawaited(const TryonHistoryRoute().push(context)),
          onOpen: (tryon) => unawaited(
            TryonViewerRoute(tryon.id, $extra: tryon).push(context),
          ),
          onBrowseFeed: () => const FeedRoute().go(context),
        ),
        onOpenStylistChats: () => const StylistHistoryRoute().go(context),
        onOpenSettings: () => unawaited(const SettingsRoute().push(context)),
        onEdit: (section) => unawaited(ProfileEditRoute(section).push(context)),
        onCropAvatar: (photo) =>
            unawaited(AvatarCropRoute($extra: photo).push(context)),
      );
    },
  );
}

class AvatarCropRoute extends GoRouteData with $AvatarCropRoute {
  const new({this.$extra});

  final Uint8List? $extra;

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      $extra == null ? const ProfileRoute().location : null;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return AvatarCropPage(
      photo: $extra!,
      onClose: () => router.canPop()
          ? router.pop()
          : router.go(const ProfileRoute().location),
    );
  }
}

class TryonHistoryRoute extends GoRouteData with $TryonHistoryRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return TryonHistoryPage(
      onBack: () => router.canPop()
          ? router.pop()
          : router.go(const ProfileRoute().location),
      onOpen: (tryon) =>
          unawaited(TryonViewerRoute(tryon.id, $extra: tryon).push(context)),
      onBrowseFeed: () => const FeedRoute().go(context),
    );
  }
}

class ProfileEditRoute extends GoRouteData with $ProfileEditRoute {
  const new(this.section);

  final ProfileSection section;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return ProfileEditPage(
      key: ValueKey(section),
      section: section,
      onDone: () => router.canPop()
          ? router.pop()
          : router.go(const ProfileRoute().location),
    );
  }
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    return Consumer(
      builder: (context, ref, _) => SettingsPage(
        email: ref.watch(currentAccountProvider).value?.email,
        onBack: () => router.canPop()
            ? router.pop()
            : router.go(const ProfileRoute().location),
        onChangePassword: () =>
            unawaited(const ChangePasswordRoute().push(context)),
        onOpenAdmin:
            ref.watch(currentAccountProvider).value?.role == AccountRole.admin
            ? () => unawaited(const AdminRoute().push(context))
            : null,
      ),
    );
  }
}

class ChangePasswordRoute extends GoRouteData with $ChangePasswordRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final router = GoRouter.of(context);
    void back() => router.canPop()
        ? router.pop()
        : router.go(const SettingsRoute().location);
    return ChangePasswordPage(onBack: back, onDone: back);
  }
}
