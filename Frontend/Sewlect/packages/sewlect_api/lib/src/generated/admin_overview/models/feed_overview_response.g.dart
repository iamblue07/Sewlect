// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_overview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedOverviewResponse _$FeedOverviewResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['popularOutfits'],
    disallowNullValues: const ['popularOutfits'],
  );
  return FeedOverviewResponse(
    popularOutfits: FeedOverviewResponse._read_popularOutfits(
      json['popularOutfits'],
    ),
    popularityRefreshedAt: FeedOverviewResponse._read_popularityRefreshedAt(
      json['popularityRefreshedAt'],
    ),
    additionalProperties:
        FeedOverviewResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FeedOverviewResponse._readExtras(
            FeedOverviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FeedOverviewResponseToJson(
  FeedOverviewResponse instance,
) => <String, dynamic>{
  'popularOutfits': ?FeedOverviewResponse._write_popularOutfits(
    instance.popularOutfits,
  ),
  'popularityRefreshedAt': ?FeedOverviewResponse._write_popularityRefreshedAt(
    instance.popularityRefreshedAt,
  ),
};
