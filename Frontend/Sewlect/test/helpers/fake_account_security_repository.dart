import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/features/auth/auth.dart';

final class FakeAccountSecurityRepository implements AccountSecurityRepository {
  Future<PasswordChange> Function(String current, Password next)? changeAnswer;
  Future<AccountDeletion> Function(String password)? deleteAnswer;
  final List<(String, String)> changes = [];
  final List<String> deletions = [];

  @override
  Future<PasswordChange> changePassword(String current, Password next) {
    changes.add((current, next.value));
    return changeAnswer?.call(current, next) ??
        Future.value(
          PasswordChange.accepted(
            TokenPair(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
              accessExpiresAt: DateTime.utc(2030),
            ),
          ),
        );
  }

  @override
  Future<AccountDeletion> deleteAccount(String password) {
    deletions.add(password);
    return deleteAnswer?.call(password) ??
        Future.value(AccountDeletion.deleted);
  }
}
