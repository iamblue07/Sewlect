// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_product_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditProductSnapshot _$AuditProductSnapshotFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'retired'],
    disallowNullValues: const ['productId', 'retired'],
  );
  return AuditProductSnapshot(
    productId: json['productId'] as String,
    name: json['name'] as String?,
    imageUrl: json['imageUrl'] as String?,
    description: json['description'] as String?,
    basePrice: json['basePrice'] as num?,
    currency: json['currency'] as String?,
    garmentRole: AuditProductSnapshot._read_garmentRole(json['garmentRole']),
    retired: json['retired'] as bool,
    gender: json['gender'] as String?,
    articleType: json['articleType'] as String?,
    baseColour: json['baseColour'] as String?,
    usage: json['usage'] as String?,
    auditedAt: AuditProductSnapshot._read_auditedAt(json['auditedAt']),
    additionalProperties:
        AuditProductSnapshot._extras(json, 'additionalProperties') == null
        ? const {}
        : AuditProductSnapshot._readExtras(
            AuditProductSnapshot._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuditProductSnapshotToJson(
  AuditProductSnapshot instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'name': ?instance.name,
  'imageUrl': ?instance.imageUrl,
  'description': ?instance.description,
  'basePrice': ?instance.basePrice,
  'currency': ?instance.currency,
  'garmentRole': ?AuditProductSnapshot._write_garmentRole(instance.garmentRole),
  'retired': instance.retired,
  'gender': ?instance.gender,
  'articleType': ?instance.articleType,
  'baseColour': ?instance.baseColour,
  'usage': ?instance.usage,
  'auditedAt': ?AuditProductSnapshot._write_auditedAt(instance.auditedAt),
};
