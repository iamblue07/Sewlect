import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/app/router/launch_policy.dart';
import 'package:sewlect/app/router/pending_link.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../helpers/fake_account_repository.dart';

void main() {
  const unknown = SessionState.unknown();
  const signedOut = SessionState.signedOut(reason: SignedOutReason.noSession);
  const signedIn = SessionState.signedIn();

  const noAccount = AsyncData<Account?>(null);
  const loading = AsyncLoading<Account?>();
  const failed = AsyncError<Account?>(AppFailure.network(), StackTrace.empty);
  final needsProfile = AsyncData<Account?>(testAccount(profileComplete: false));
  final needsStyles = AsyncData<Account?>(testAccount(stylesChosen: false));
  final complete = AsyncData<Account?>(testAccount());
  final completeWithoutPhoto = AsyncData<Account?>(
    testAccount(frontPhotoUploaded: false),
  );
  final admin = AsyncData<Account?>(testAccount(role: AccountRole.admin));
  final adminNeedsProfile = AsyncData<Account?>(
    testAccount(role: AccountRole.admin, profileComplete: false),
  );

  const anyLocations = [
    '/launch',
    '/sign-in',
    '/create-account',
    '/onboarding',
    '/onboarding/profile',
    '/onboarding/style',
    '/feed',
    '/profile',
    '/o/outfit-1',
  ];

  final rows =
      <
        ({
          String name,
          SessionState session,
          AsyncValue<Account?> account,
          List<String> requested,
          String? expected,
        })
      >[
        (
          name: 'unknown session waits on launch',
          session: unknown,
          account: noAccount,
          requested: [
            '/sign-in',
            '/onboarding',
            '/feed',
            '/profile',
            '/o/outfit-1',
          ],
          expected: '/launch',
        ),
        (
          name: 'unknown session stays on launch',
          session: unknown,
          account: noAccount,
          requested: ['/launch'],
          expected: null,
        ),
        (
          name: 'signed out stays on the auth routes',
          session: signedOut,
          account: noAccount,
          requested: ['/sign-in', '/create-account'],
          expected: null,
        ),
        (
          name: 'signed out goes to sign in from anywhere else',
          session: signedOut,
          account: noAccount,
          requested: [
            '/launch',
            '/onboarding',
            '/feed',
            '/profile',
            '/o/outfit-1',
          ],
          expected: '/sign-in',
        ),
        (
          name: 'signed in while the account loads goes to launch',
          session: signedIn,
          account: loading,
          requested: ['/sign-in', '/onboarding', '/feed'],
          expected: '/launch',
        ),
        (
          name: 'signed in with a failed account load goes to launch',
          session: signedIn,
          account: failed,
          requested: ['/sign-in', '/create-account', '/onboarding', '/feed'],
          expected: '/launch',
        ),
        (
          name: 'signed in while loading or failed stays on launch',
          session: signedIn,
          account: failed,
          requested: ['/launch'],
          expected: null,
        ),
        (
          name: 'an incomplete profile goes to the profile step',
          session: signedIn,
          account: needsProfile,
          requested: [
            '/launch',
            '/sign-in',
            '/create-account',
            '/onboarding',
            '/feed',
            '/o/outfit-1',
          ],
          expected: '/onboarding/profile',
        ),
        (
          name: 'a missing front photo goes to the profile step',
          session: signedIn,
          account: completeWithoutPhoto,
          requested: ['/launch', '/onboarding', '/feed', '/profile'],
          expected: '/onboarding/profile',
        ),
        (
          name: 'unchosen styles go to the style step',
          session: signedIn,
          account: needsStyles,
          requested: ['/launch', '/onboarding', '/profile', '/o/outfit-1'],
          expected: '/onboarding/style',
        ),
        (
          name: 'needing onboarding stays on any step',
          session: signedIn,
          account: needsProfile,
          requested: ['/onboarding/profile', '/onboarding/style'],
          expected: null,
        ),
        (
          name: 'a missing front photo stays on any step',
          session: signedIn,
          account: completeWithoutPhoto,
          requested: ['/onboarding/profile', '/onboarding/style'],
          expected: null,
        ),
        (
          name: 'a complete account leaves launch, auth and onboarding',
          session: signedIn,
          account: complete,
          requested: [
            '/launch',
            '/sign-in',
            '/create-account',
            '/onboarding',
            '/onboarding/profile',
            '/onboarding/style',
          ],
          expected: '/feed',
        ),
        (
          name: 'a complete account stays anywhere else',
          session: signedIn,
          account: complete,
          requested: ['/feed', '/stylist', '/saved', '/profile', '/o/outfit-1'],
          expected: null,
        ),
        (
          name: 'a user is kept out of the admin console',
          session: signedIn,
          account: complete,
          requested: [
            '/admin',
            '/admin/jobs',
            '/admin/jobs/job-1',
            '/admin/models',
            '/admin/audit',
          ],
          expected: '/feed',
        ),
        (
          name: 'a route that only looks like the console is not guarded',
          session: signedIn,
          account: complete,
          requested: ['/administrator'],
          expected: null,
        ),
        (
          name: 'an admin reaches every console page',
          session: signedIn,
          account: admin,
          requested: [
            '/admin',
            '/admin/jobs',
            '/admin/jobs/job-1',
            '/admin/models',
            '/admin/audit',
          ],
          expected: null,
        ),
        (
          name: 'an admin who has not finished onboarding still onboards first',
          session: signedIn,
          account: adminNeedsProfile,
          requested: ['/admin'],
          expected: '/onboarding/profile',
        ),
      ];

  for (final row in rows) {
    for (final location in row.requested) {
      test('${row.name} ($location)', () {
        expect(
          LaunchPolicy.redirect(
            session: row.session,
            account: row.account,
            location: location,
            pending: PendingLink(),
          ),
          row.expected,
        );
      });
    }
  }

  test('every requested location is covered', () {
    final covered = {for (final row in rows) ...row.requested};

    expect(covered, containsAll(anyLocations));
  });

  group('pending link', () {
    late PendingLink pending;

    setUp(() => pending = PendingLink());

    String? redirect(
      SessionState session,
      AsyncValue<Account?> account,
      String location,
    ) => LaunchPolicy.redirect(
      session: session,
      account: account,
      location: location,
      pending: pending,
    );

    test('a cold start on an outfit returns to it once', () {
      expect(redirect(unknown, noAccount, '/o/o1'), '/launch');
      expect(redirect(signedIn, loading, '/launch'), isNull);
      expect(redirect(signedIn, complete, '/launch'), '/o/o1');
      expect(redirect(signedIn, complete, '/o/o1'), isNull);
      expect(redirect(signedIn, complete, '/launch'), '/feed');
    });

    test('it survives signing in', () {
      expect(redirect(signedOut, noAccount, '/o/o1'), '/sign-in');
      expect(redirect(signedOut, noAccount, '/create-account'), isNull);
      expect(redirect(signedIn, loading, '/create-account'), '/launch');
      expect(redirect(signedIn, complete, '/launch'), '/o/o1');
    });

    test('it survives onboarding', () {
      expect(redirect(signedIn, needsProfile, '/o/o1'), '/onboarding/profile');
      expect(redirect(signedIn, needsStyles, '/onboarding/style'), isNull);
      expect(redirect(signedIn, complete, '/onboarding/style'), '/o/o1');
    });

    test('the latest outfit wins', () {
      redirect(unknown, noAccount, '/o/o1');
      redirect(unknown, noAccount, '/o/o2');

      expect(redirect(signedIn, complete, '/launch'), '/o/o2');
    });

    for (final location in ['/o/o1/adjust', '/o', '/o/', '/profile']) {
      test('$location is not remembered', () {
        redirect(unknown, noAccount, location);

        expect(redirect(signedIn, complete, '/launch'), '/feed');
      });
    }

    test('clearing forgets it', () {
      redirect(unknown, noAccount, '/o/o1');
      pending.clear();

      expect(redirect(signedIn, complete, '/launch'), '/feed');
    });
  });
}
