import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/profile/data/mappers/account_mapper.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/data/mappers/tryon_mapper.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

void main() {
  Map<String, Object?> accountJson(String role) => {
    'id': 'a1',
    'email': 'daniel@sewlect.app',
    'role': role,
    'createdAt': '2026-11-30T10:00:00Z',
    'onboarding': {
      'profileComplete': true,
      'stylesChosen': true,
      'frontPhotoUploaded': true,
    },
  };

  group('account role', () {
    AccountRole roleOf(String role) =>
        api.AccountResponse.fromJson(accountJson(role)).toDomain().role;

    test('the three roles map, and an unknown one is a standard account', () {
      expect(roleOf('USER'), AccountRole.user);
      expect(roleOf('PREMIUM'), AccountRole.premium);
      expect(roleOf('ADMIN'), AccountRole.admin);
      expect(roleOf('SOMETHING_NEW'), AccountRole.user);
    });

    test('Premium and admin accounts can render, a standard one cannot', () {
      expect(AccountRole.user.canRenderTryons, isFalse);
      expect(AccountRole.premium.canRenderTryons, isTrue);
      expect(AccountRole.admin.canRenderTryons, isTrue);
    });
  });

  group('try-on quota', () {
    api.TryonQuotaResponse quota({required bool free}) =>
        api.TryonQuotaResponse.fromJson({
          'limit': 5,
          'remaining': 3,
          'freeTryonAvailable': free,
        });

    test('keeps whether the free render is still there', () {
      expect(quota(free: true).toDomain().freeTryonAvailable, isTrue);
      expect(quota(free: false).toDomain().freeTryonAvailable, isFalse);
    });

    test('a quota built without it has no free render', () {
      expect(
        const TryonQuota(limit: 5, remaining: 5).freeTryonAvailable,
        isFalse,
      );
    });
  });
}
