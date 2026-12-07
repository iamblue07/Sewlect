// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_job_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminJobPageResponse _$AdminJobPageResponseFromJson(Map<String, dynamic> json) {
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
  return AdminJobPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => AdminJobResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    page: AdminJobPageResponse._read_page(json['page']),
    size: AdminJobPageResponse._read_size(json['size']),
    totalElements: AdminJobPageResponse._read_totalElements(
      json['totalElements'],
    ),
    totalPages: AdminJobPageResponse._read_totalPages(json['totalPages']),
    additionalProperties:
        AdminJobPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminJobPageResponse._readExtras(
            AdminJobPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminJobPageResponseToJson(
  AdminJobPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': ?AdminJobPageResponse._write_page(instance.page),
  'size': ?AdminJobPageResponse._write_size(instance.size),
  'totalElements': ?AdminJobPageResponse._write_totalElements(
    instance.totalElements,
  ),
  'totalPages': ?AdminJobPageResponse._write_totalPages(instance.totalPages),
};
