import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/app/router/app_routes.dart';
import 'package:sewlect/app/router/pending_link.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/profile/profile.dart';

abstract final class LaunchPolicy {
  static bool isReady({
    required SessionState session,
    required AsyncValue<Account?> account,
  }) {
    final current = account.value;
    return session is SessionSignedIn &&
        current != null &&
        OnboardingStep.startFor(current.onboarding) == null;
  }

  static String? redirect({
    required SessionState session,
    required AsyncValue<Account?> account,
    required String location,
    required PendingLink pending,
  }) {
    final target = _target(
      session: session,
      account: account,
      location: location,
    );
    if (target == const FeedRoute().location &&
        isReady(session: session, account: account)) {
      return pending.take() ?? target;
    }
    if (target != null) {
      pending.remember(location);
    }
    return target;
  }

  static bool _isAdminLocation(String location) {
    final admin = const AdminRoute().location;
    return location == admin || location.startsWith('$admin/');
  }

  static String? _target({
    required SessionState session,
    required AsyncValue<Account?> account,
    required String location,
  }) {
    final launch = const LaunchRoute().location;
    final signIn = const SignInRoute().location;
    final createAccount = const CreateAccountRoute().location;
    final onboarding = const OnboardingRoute().location;
    final steps = {
      for (final step in OnboardingStep.values)
        OnboardingRoute.locationOf(step),
    };

    String? stayOr(String target) => location == target ? null : target;

    return switch (session) {
      SessionUnknown() => stayOr(launch),
      SessionSignedOut() =>
        location == signIn || location == createAccount ? null : signIn,
      SessionSignedIn() => switch (account.value) {
        null => stayOr(launch),
        final current => switch (OnboardingStep.startFor(current.onboarding)) {
          final start? =>
            steps.contains(location) ? null : OnboardingRoute.locationOf(start),
          null =>
            {
                      launch,
                      signIn,
                      createAccount,
                      onboarding,
                      ...steps,
                    }.contains(location) ||
                    (_isAdminLocation(location) &&
                        current.role != AccountRole.admin)
                ? const FeedRoute().location
                : null,
        },
      },
    };
  }
}
