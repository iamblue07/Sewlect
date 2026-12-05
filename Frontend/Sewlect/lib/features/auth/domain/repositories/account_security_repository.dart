import 'package:sewlect/features/auth/domain/enums/account_deletion.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect/features/auth/domain/models/password_change.dart';

abstract interface class AccountSecurityRepository {
  Future<PasswordChange> changePassword(String current, Password next);

  Future<AccountDeletion> deleteAccount(String password);
}
