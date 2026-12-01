// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationPageResponse _$ConversationPageResponseFromJson(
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
  return ConversationPageResponse(
    items: (json['items'] as List<dynamic>)
        .map(
          (e) =>
              ConversationSummaryResponse.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    page: ConversationPageResponse._read_page(json['page']),
    size: ConversationPageResponse._read_size(json['size']),
    totalElements: ConversationPageResponse._read_totalElements(
      json['totalElements'],
    ),
    totalPages: ConversationPageResponse._read_totalPages(json['totalPages']),
    additionalProperties:
        ConversationPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ConversationPageResponse._readExtras(
            ConversationPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConversationPageResponseToJson(
  ConversationPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': ?ConversationPageResponse._write_page(instance.page),
  'size': ?ConversationPageResponse._write_size(instance.size),
  'totalElements': ?ConversationPageResponse._write_totalElements(
    instance.totalElements,
  ),
  'totalPages': ?ConversationPageResponse._write_totalPages(
    instance.totalPages,
  ),
};
