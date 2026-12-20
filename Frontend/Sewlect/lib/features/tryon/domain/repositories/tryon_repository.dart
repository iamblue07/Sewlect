import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_quota.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_status.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';

abstract interface class TryonRepository {
  Future<TryonStatus?> latest(String outfitId);

  Future<TryonStatus> submit(String outfitId, {required bool fresh});

  Future<TryonStatus> status(String requestId);

  Future<TryonQuota> quota();

  /// No [size] means the usual page size.
  Future<Paged<TryonSummary>> history({required int page, int? size});
}
