import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/wear_source.dart';
import 'package:sewlect/features/admin/domain/models/wear_fact.dart';
import 'package:sewlect/features/admin/domain/models/wear_profile.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension WearProfileMapper on api.AdminWearProfileResponse {
  WearProfile toDomain() => WearProfile(
    productId: productId,
    name: name,
    articleType: articleType,
    garmentRole: garmentRole?.toJson(),
    profiledAt: profiledAt?.toUtc(),
    // A fact this app doesn't know is left out, so the sheet shows only what
    // it can change.
    facts: [
      for (final fact in facts)
        ?_fact(fact),
    ],
  );

  static WearFact? _fact(api.WearFactResponse fact) {
    final attribute = WearAttribute.fromWire(fact.attribute.toJson());
    if (attribute == null) {
      return null;
    }
    final source = fact.source?.toJson();
    return WearFact(
      attribute: attribute,
      options: fact.options,
      value: fact.value,
      source: [
        for (final candidate in WearSource.values)
          if (candidate.wire == source) candidate,
      ].firstOrNull,
      confidence: fact.confidence?.toDouble(),
    );
  }
}

extension WearChangesMapper on Map<WearAttribute, String> {
  api.WearProfileUpdateRequest toRequest() => api.WearProfileUpdateRequest(
    facts: {for (final entry in entries) entry.key.wire: entry.value},
  );
}
