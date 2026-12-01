import 'dart:async';

import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';

final class FakeAuthRepository implements AuthRepository {
  final List<(String, EmailAddress, Password)> calls = [];
  Completer<TokenPair>? pending;
  Object? failure;

  static final pair = TokenPair(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessExpiresAt: DateTime.utc(2030),
  );

  @override
  Future<TokenPair> signIn(EmailAddress email, Password password) =>
      _answer('signIn', email, password);

  @override
  Future<TokenPair> register(EmailAddress email, Password password) =>
      _answer('register', email, password);

  @override
  Future<void> signOut() async {}

  Future<TokenPair> _answer(
    String method,
    EmailAddress email,
    Password password,
  ) {
    calls.add((method, email, password));
    if (pending case final completer?) {
      return completer.future;
    }
    if (failure case final error?) {
      return Future.error(error);
    }
    return Future.value(pair);
  }
}
