// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_outfits_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedOutfitsResponse _$SavedOutfitsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'items',
      'page',
      'size',
      'totalElements',
      'totalPages',
    ],
    disallowNullValues: const [
      'items',
      'page',
      'size',
      'totalElements',
      'totalPages',
    ],
  );
  return SavedOutfitsResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => OutfitResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    page: SavedOutfitsResponse._read_page(json['page']),
    size: SavedOutfitsResponse._read_size(json['size']),
    totalElements: SavedOutfitsResponse._read_totalElements(
      json['totalElements'],
    ),
    totalPages: SavedOutfitsResponse._read_totalPages(json['totalPages']),
    additionalProperties:
        SavedOutfitsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SavedOutfitsResponse._readExtras(
            SavedOutfitsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SavedOutfitsResponseToJson(
  SavedOutfitsResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': ?SavedOutfitsResponse._write_page(instance.page),
  'size': ?SavedOutfitsResponse._write_size(instance.size),
  'totalElements': ?SavedOutfitsResponse._write_totalElements(
    instance.totalElements,
  ),
  'totalPages': ?SavedOutfitsResponse._write_totalPages(instance.totalPages),
};
