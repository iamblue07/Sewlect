// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TryonPageResponse _$TryonPageResponseFromJson(Map<String, dynamic> json) {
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
  return TryonPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => TryonSummaryResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    page: TryonPageResponse._read_page(json['page']),
    size: TryonPageResponse._read_size(json['size']),
    totalElements: TryonPageResponse._read_totalElements(json['totalElements']),
    totalPages: TryonPageResponse._read_totalPages(json['totalPages']),
    additionalProperties:
        TryonPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : TryonPageResponse._readExtras(
            TryonPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TryonPageResponseToJson(TryonPageResponse instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': ?TryonPageResponse._write_page(instance.page),
      'size': ?TryonPageResponse._write_size(instance.size),
      'totalElements': ?TryonPageResponse._write_totalElements(
        instance.totalElements,
      ),
      'totalPages': ?TryonPageResponse._write_totalPages(instance.totalPages),
    };
