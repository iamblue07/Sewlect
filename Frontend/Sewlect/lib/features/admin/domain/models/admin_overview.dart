import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';

part 'admin_overview.freezed.dart';

@freezed
abstract class CatalogHealth with _$CatalogHealth {
  const factory({
    required int products,
    required int enriched,
    required int embedded,
    required int missingEmbedding,
    required int retired,
    required int audited,
    required int auditable,
    required Map<AuditVerdict, int> openAudits,
    required int wearProfiled,
    required int wearProfilable,
  }) = _CatalogHealth;

  const new _();

  int get flagged => openAudits.values.fold(0, (sum, count) => sum + count);

  int openOf(AuditVerdict verdict) => openAudits[verdict] ?? 0;
}

@freezed
abstract class SystemHealth with _$SystemHealth {
  const factory({required bool redisUp, int? databaseSizeBytes}) =
      _SystemHealth;
}

/// What the feed's "Liked by others" mix has to draw on.
@freezed
abstract class FeedOverview with _$FeedOverview {
  const factory({
    /// Outfits with enough likes lately to count as popular.
    required int popularOutfits,

    /// When they were last counted. Null before the first count.
    DateTime? popularityRefreshedAt,
  }) = _FeedOverview;
}

@freezed
abstract class AdminOverview with _$AdminOverview {
  const factory({
    required CatalogHealth catalog,
    required FeedOverview feed,
    required AdminModels models,
    required List<AdminJob> jobs,
    required SystemHealth health,
  }) = _AdminOverview;
}
