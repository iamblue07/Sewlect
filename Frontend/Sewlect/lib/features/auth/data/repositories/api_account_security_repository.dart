import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/session/auth_response_tokens.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/features/auth/domain/enums/account_deletion.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect/features/auth/domain/models/password_change.dart';
import 'package:sewlect/features/auth/domain/repositories/account_security_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAccountSecurityRepository implements AccountSecurityRepository {
  new({required this._client, required this._session});

  final AccountClient _client;
  final SessionController _session;

  @override
  Future<PasswordChange> changePassword(String current, Password next) async {
    try {
      final response = await guardApiCall(
        () => _client.changePassword(
          body: ChangePasswordRequest(
            currentPassword: current,
            newPassword: next.value,
          ),
        ),
      );
      return PasswordChange.accepted(response.toTokenPair());
    } on ValidationFailure catch (failure) {
      if (failure.fieldErrors.isNotEmpty) {
        rethrow;
      }
      return const PasswordChange.wrongPassword();
    }
  }

  @override
  Future<AccountDeletion> deleteAccount(String password) async {
    try {
      await guardApiCall(
        () => _client.deleteAccount(
          body: DeleteAccountRequest(password: password),
        ),
      );
    } on ValidationFailure catch (failure) {
      if (failure.fieldErrors.isNotEmpty) {
        rethrow;
      }
      return AccountDeletion.wrongPassword;
    }
    await _session.end(reason: SignedOutReason.accountDeleted);
    return AccountDeletion.deleted;
  }
}
