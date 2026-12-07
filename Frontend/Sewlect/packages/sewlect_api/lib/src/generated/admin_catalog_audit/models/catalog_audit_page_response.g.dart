// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_audit_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogAuditPageResponse _$CatalogAuditPageResponseFromJson(
  Map<String, dynamic> json,
) {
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
  return CatalogAuditPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => CatalogAuditResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    page: CatalogAuditPageResponse._read_page(json['page']),
    size: CatalogAuditPageResponse._read_size(json['size']),
    totalElements: CatalogAuditPageResponse._read_totalElements(
      json['totalElements'],
    ),
    totalPages: CatalogAuditPageResponse._read_totalPages(json['totalPages']),
    additionalProperties:
        CatalogAuditPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogAuditPageResponse._readExtras(
            CatalogAuditPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogAuditPageResponseToJson(
  CatalogAuditPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': ?CatalogAuditPageResponse._write_page(instance.page),
  'size': ?CatalogAuditPageResponse._write_size(instance.size),
  'totalElements': ?CatalogAuditPageResponse._write_totalElements(
    instance.totalElements,
  ),
  'totalPages': ?CatalogAuditPageResponse._write_totalPages(
    instance.totalPages,
  ),
};
