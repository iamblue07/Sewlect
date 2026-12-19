enum AdminJobKind {
  embedMissing('EMBED_MISSING', usesAi: true),
  reembedAll('REEMBED_ALL', usesAi: true),
  catalogAudit('CATALOG_AUDIT', usesAi: true),
  auditBulkApply('AUDIT_BULK_APPLY'),
  auditBulkRetire('AUDIT_BULK_RETIRE'),
  auditPinRepair('AUDIT_PIN_REPAIR'),
  wearProfile('WEAR_PROFILE', usesAi: true),
  clearOutfitCache('CLEAR_OUTFIT_CACHE'),

  /// The feed cleanup. The type keeps its old name so stored jobs still read.
  dropRetiredFeedEntries('DROP_RETIRED_FEED_ENTRIES'),
  outfitRescore('OUTFIT_RESCORE'),
  unknown('');

  new(this.wire, {this.usesAi = false});

  final String wire;

  /// Jobs that call a model show the orb as their icon.
  final bool usesAi;

  /// Jobs that write product vectors, which hold up an embedding swap.
  bool get writesEmbeddings => this == embedMissing || this == reembedAll;

  static AdminJobKind fromWire(String wire) => values.firstWhere(
    (kind) => kind.wire == wire && kind != unknown,
    orElse: () => unknown,
  );
}
