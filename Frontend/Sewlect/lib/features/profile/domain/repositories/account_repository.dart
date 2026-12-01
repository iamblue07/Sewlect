import 'package:sewlect/features/profile/domain/models/account.dart';

abstract interface class AccountRepository {
  Future<Account> getCurrent();
}
