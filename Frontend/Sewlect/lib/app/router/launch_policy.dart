import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/app/router/app_routes.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/profile/profile.dart';

abstract final class LaunchPolicy {
  static String? redirect({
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
                }.contains(location)
                ? const FeedRoute().location
                : null,
        },
      },
    };
  }
}
