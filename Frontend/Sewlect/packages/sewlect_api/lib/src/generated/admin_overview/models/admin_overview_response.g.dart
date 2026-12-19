// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverviewResponse _$AdminOverviewResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['catalog', 'models', 'jobs', 'health', 'feed'],
    disallowNullValues: const ['catalog', 'models', 'jobs', 'health', 'feed'],
  );
  return AdminOverviewResponse(
    catalog: CatalogOverviewResponse.fromJson(
      json['catalog'] as Map<String, dynamic>,
    ),
    models: AdminModelsResponse.fromJson(
      json['models'] as Map<String, dynamic>,
    ),
    jobs: (json['jobs'] as List<dynamic>)
        .map((e) => AdminJobResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    health: HealthResponse.fromJson(json['health'] as Map<String, dynamic>),
    feed: FeedOverviewResponse.fromJson(json['feed'] as Map<String, dynamic>),
    additionalProperties:
        AdminOverviewResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminOverviewResponse._readExtras(
            AdminOverviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminOverviewResponseToJson(
  AdminOverviewResponse instance,
) => <String, dynamic>{
  'catalog': instance.catalog.toJson(),
  'models': instance.models.toJson(),
  'jobs': instance.jobs.map((e) => e.toJson()).toList(),
  'health': instance.health.toJson(),
  'feed': instance.feed.toJson(),
};
