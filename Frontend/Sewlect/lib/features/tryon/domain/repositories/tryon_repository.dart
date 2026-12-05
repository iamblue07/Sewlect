import 'package:sewlect/features/tryon/domain/models/tryon_list_page.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_quota.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_status.dart';

abstract interface class TryonRepository {
  Future<TryonStatus?> latest(String outfitId);

  Future<TryonStatus> submit(String outfitId, {required bool fresh});

  Future<TryonStatus> status(String requestId);

  Future<TryonQuota> quota();

  Future<TryonListPage> history({required int page, int size = 20});
}
