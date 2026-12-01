import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';

abstract interface class AuthRepository {
  Future<TokenPair> signIn(EmailAddress email, Password password);

  Future<TokenPair> register(EmailAddress email, Password password);

  Future<void> signOut();
}
