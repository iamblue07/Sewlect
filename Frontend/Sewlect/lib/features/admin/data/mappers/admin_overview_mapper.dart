import 'package:sewlect/features/admin/data/mappers/admin_job_mapper.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension AdminModelsMapper on api.AdminModelsResponse {
  AdminModels toDomain() => AdminModels(
    roles: [
      for (final role in roles)
        if (ModelRole.fromWire(role.role.toJson()) case final known?)
          ModelChoice(
            role: known,
            activeModel: role.activeModel,
            selectable: role.selectable,
            allowedModels: role.allowedModels,
          ),
    ],
    guardModel: guardModel,
    shadow: EmbeddingShadow(
      model: shadow.model,
      previousActive: shadow.previousActive,
      filled: shadow.filled,
      total: shadow.total,
      indexReady: shadow.indexReady,
      complete: shadow.complete,
    ),
  );
}

extension AdminOverviewMapper on api.AdminOverviewResponse {
  AdminOverview toDomain() => AdminOverview(
    catalog: CatalogHealth(
      products: catalog.products,
      enriched: catalog.enriched,
      embedded: catalog.embedded,
      missingEmbedding: catalog.missingEmbedding,
      retired: catalog.retired,
      audited: catalog.audited,
      auditable: catalog.auditable,
      openAudits: {
        for (final entry in catalog.openAuditsByVerdict.entries)
          AuditVerdict.fromWire(entry.key): entry.value,
      }..remove(AuditVerdict.unknown),
      wearProfiled: catalog.wearProfiled,
      wearProfilable: catalog.wearProfilable,
    ),
    feed: FeedOverview(
      popularOutfits: feed.popularOutfits,
      popularityRefreshedAt: feed.popularityRefreshedAt?.toUtc(),
    ),
    models: models.toDomain(),
    jobs: [for (final job in jobs) job.toDomain()],
    health: SystemHealth(
      redisUp: health.redisUp,
      databaseSizeBytes: health.databaseSizeBytes,
    ),
  );
}
