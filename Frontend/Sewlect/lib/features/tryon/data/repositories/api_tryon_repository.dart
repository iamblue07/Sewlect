import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/tryon/data/mappers/tryon_mapper.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_list_page.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_quota.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_status.dart';
import 'package:sewlect/features/tryon/domain/repositories/tryon_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiTryonRepository implements TryonRepository {
  new({required this._client});

  final VirtualTryOnClient _client;

  @override
  Future<TryonStatus?> latest(String outfitId) async {
    try {
      final response = await guardApiCall(
        () => _client.findLatest(outfitId: outfitId),
      );
      return response.toDomain();
    } on NotFoundFailure {
      return null;
    }
  }

  @override
  Future<TryonStatus> submit(String outfitId, {required bool fresh}) async =>
      (await guardApiCall(
        () => _client.submit(
          body: TryonSubmitRequest(
            outfitId: outfitId,
            fresh: fresh ? true : null,
          ),
        ),
      )).toDomain();

  @override
  Future<TryonStatus> status(String requestId) async =>
      (await guardApiCall(() => _client.getStatus(requestId: requestId)))
          .toDomain();

  @override
  Future<TryonQuota> quota() async =>
      (await guardApiCall(_client.getQuota)).toDomain();

  @override
  Future<TryonListPage> history({required int page, int size = 20}) async =>
      (await guardApiCall(() => _client.listOwn(page: page, size: size)))
          .toDomain();
}
