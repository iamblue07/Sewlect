import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';

part 'admin_audit_lookups.g.dart';

/// The values an attribute can take, most used first. Kept for the session.
@Riverpod(keepAlive: true)
Future<List<VocabularyValue>> adminVocabulary(
  Ref ref,
  AuditAttribute attribute,
) => ref.watch(adminAuditRepositoryProvider).vocabulary(attribute);

/// How many audits and changes a bulk apply at this confidence would take.
/// [hundredths] is the confidence in hundredths so equal choices share one
/// request.
@riverpod
Future<BulkPreview> adminBulkPreview(Ref ref, int hundredths) =>
    ref.watch(adminAuditRepositoryProvider).bulkPreview(hundredths / 100);
