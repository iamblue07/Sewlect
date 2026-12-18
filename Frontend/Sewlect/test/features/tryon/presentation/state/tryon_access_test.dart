import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';

void main() {
  const none = TryonQuota(limit: 5, remaining: 5);
  const free = TryonQuota(limit: 5, remaining: 5, freeTryonAvailable: true);

  TryonAccess of({
    AccountRole? role,
    TryonQuota? quota,
    bool premiumRequired = false,
  }) => TryonAccess.of(
    role: role,
    quota: quota,
    premiumRequired: premiumRequired,
  );

  test('a Premium account or an admin renders as it likes', () {
    for (final role in [AccountRole.premium, AccountRole.admin]) {
      expect(of(role: role, quota: none), TryonAccess.premium);
      expect(of(role: role), TryonAccess.premium);
      // The server's refusal can only come from a stale role.
      expect(
        of(role: role, quota: none, premiumRequired: true),
        TryonAccess.premium,
      );
    }
  });

  test('a standard account with the free render has it', () {
    expect(of(role: AccountRole.user, quota: free), TryonAccess.free);
  });

  test('a standard account without it is locked', () {
    expect(of(role: AccountRole.user, quota: none), TryonAccess.locked);
  });

  test('a refused start locks even while the quota still says free', () {
    expect(
      of(role: AccountRole.user, quota: free, premiumRequired: true),
      TryonAccess.locked,
    );
  });

  test('nothing is known before the quota or the role is', () {
    expect(of(role: AccountRole.user), TryonAccess.unknown);
    expect(of(quota: none), TryonAccess.unknown);
    expect(of(), TryonAccess.unknown);
  });

  test('only a locked account cannot start', () {
    expect(TryonAccess.locked.canStart, isFalse);
    for (final access in [
      TryonAccess.unknown,
      TryonAccess.free,
      TryonAccess.premium,
    ]) {
      expect(access.canStart, isTrue, reason: access.name);
    }
  });
}
