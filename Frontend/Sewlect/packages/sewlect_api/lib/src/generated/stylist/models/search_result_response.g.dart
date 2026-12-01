// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_result_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchResultResponse _$SearchResultResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'searchId',
      'position',
      'title',
      'matchProfile',
      'status',
      'outfits',
    ],
    disallowNullValues: const [
      'searchId',
      'position',
      'title',
      'matchProfile',
      'status',
      'outfits',
    ],
  );
  return SearchResultResponse(
    searchId: json['searchId'] as String,
    position: SearchResultResponse._read_position(json['position']),
    title: json['title'] as String,
    matchProfile: json['matchProfile'] as bool,
    status: SearchResultResponse._read_status(json['status']),
    errorMessage: json['errorMessage'] as String?,
    queryId: json['queryId'] as String?,
    outfits: (json['outfits'] as List<dynamic>)
        .map((e) => OutfitResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        SearchResultResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SearchResultResponse._readExtras(
            SearchResultResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SearchResultResponseToJson(
  SearchResultResponse instance,
) => <String, dynamic>{
  'searchId': instance.searchId,
  'position': ?SearchResultResponse._write_position(instance.position),
  'title': instance.title,
  'matchProfile': instance.matchProfile,
  'status': ?SearchResultResponse._write_status(instance.status),
  'errorMessage': ?instance.errorMessage,
  'queryId': ?instance.queryId,
  'outfits': instance.outfits.map((e) => e.toJson()).toList(),
};
