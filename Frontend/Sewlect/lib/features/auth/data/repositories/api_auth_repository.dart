import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/session/auth_response_tokens.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect/features/auth/domain/repositories/auth_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAuthRepository implements AuthRepository {
  new({
    required this._client,
    required this._tokenStore,
    required this._session,
  });

  final AuthenticationClient _client;
  final TokenStore _tokenStore;
  final SessionController _session;

  @override
  Future<TokenPair> signIn(EmailAddress email, Password password) async {
    final response = await guardApiCall(
      () => _client.login(
        body: LoginRequest(email: email.value, password: password.value),
      ),
    );
    return response.toTokenPair();
  }

  @override
  Future<TokenPair> register(EmailAddress email, Password password) async {
    final response = await guardApiCall(
      () => _client.register(
        body: RegisterRequest(email: email.value, password: password.value),
      ),
    );
    return response.toTokenPair();
  }

  @override
  Future<void> signOut() => _session.signOutByUser(_revoke);

  Future<void> _revoke() async {
    try {
      if (await _tokenStore.read() case TokenPair(:final refreshToken)) {
        await guardApiCall(
          () => _client.logout(body: LogoutRequest(refreshToken: refreshToken)),
        );
      }
    } on AppFailure {
      return;
    }
  }
}
