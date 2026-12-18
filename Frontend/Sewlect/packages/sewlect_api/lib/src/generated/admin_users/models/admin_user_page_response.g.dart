// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserPageResponse _$AdminUserPageResponseFromJson(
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
  return AdminUserPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => AdminUserResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    page: AdminUserPageResponse._read_page(json['page']),
    size: AdminUserPageResponse._read_size(json['size']),
    totalElements: AdminUserPageResponse._read_totalElements(
      json['totalElements'],
    ),
    totalPages: AdminUserPageResponse._read_totalPages(json['totalPages']),
    additionalProperties:
        AdminUserPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminUserPageResponse._readExtras(
            AdminUserPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminUserPageResponseToJson(
  AdminUserPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': ?AdminUserPageResponse._write_page(instance.page),
  'size': ?AdminUserPageResponse._write_size(instance.size),
  'totalElements': ?AdminUserPageResponse._write_totalElements(
    instance.totalElements,
  ),
  'totalPages': ?AdminUserPageResponse._write_totalPages(instance.totalPages),
};
