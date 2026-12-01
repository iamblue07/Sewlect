import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/profile/data/mappers/account_mapper.dart';
import 'package:sewlect/features/profile/domain/models/account.dart';
import 'package:sewlect/features/profile/domain/repositories/account_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAccountRepository implements AccountRepository {
  new(this._client);

  final AccountClient _client;

  @override
  Future<Account> getCurrent() async {
    final response = await guardApiCall(_client.getAccount);
    return response.toDomain();
  }
}
