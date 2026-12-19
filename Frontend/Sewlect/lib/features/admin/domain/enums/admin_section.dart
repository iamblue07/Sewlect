import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';

/// The features the console is split into, in the order they are scrolled.
enum AdminSection {
  embeddings({AdminJobKind.embedMissing, AdminJobKind.reembedAll}),
  audit({
    AdminJobKind.catalogAudit,
    AdminJobKind.auditBulkApply,
    AdminJobKind.auditBulkRetire,
    AdminJobKind.auditPinRepair,
  }),
  outfitFacts({AdminJobKind.wearProfile}),
  feed({
    AdminJobKind.outfitRescore,
    AdminJobKind.clearOutfitCache,
    AdminJobKind.dropRetiredFeedEntries,
  }),
  stylist({}),
  users({});

  new(this.kinds);

  /// The job types that belong here. None for a feature without jobs.
  final Set<AdminJobKind> kinds;

  static AdminSection? of(AdminJobKind kind) {
    for (final section in values) {
      if (section.kinds.contains(kind)) {
        return section;
      }
    }
    return null;
  }

  /// The section a list of wire job types belongs to, from its first known one.
  static AdminSection? fromWireTypes(String? types) {
    for (final wire in (types ?? '').split(',')) {
      if (of(AdminJobKind.fromWire(wire)) case final section?) {
        return section;
      }
    }
    return null;
  }

  String get wireTypes => [for (final kind in kinds) kind.wire].join(',');
}
