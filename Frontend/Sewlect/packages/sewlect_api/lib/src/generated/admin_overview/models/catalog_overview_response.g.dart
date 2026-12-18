// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_overview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogOverviewResponse _$CatalogOverviewResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'products',
      'enriched',
      'embedded',
      'missingEmbedding',
      'retired',
      'audited',
      'auditable',
      'openAuditsByVerdict',
      'wearProfiled',
      'wearProfilable',
    ],
    disallowNullValues: const [
      'products',
      'enriched',
      'embedded',
      'missingEmbedding',
      'retired',
      'audited',
      'auditable',
      'openAuditsByVerdict',
      'wearProfiled',
      'wearProfilable',
    ],
  );
  return CatalogOverviewResponse(
    products: CatalogOverviewResponse._read_products(json['products']),
    enriched: CatalogOverviewResponse._read_enriched(json['enriched']),
    embedded: CatalogOverviewResponse._read_embedded(json['embedded']),
    missingEmbedding: CatalogOverviewResponse._read_missingEmbedding(
      json['missingEmbedding'],
    ),
    retired: CatalogOverviewResponse._read_retired(json['retired']),
    audited: CatalogOverviewResponse._read_audited(json['audited']),
    auditable: CatalogOverviewResponse._read_auditable(json['auditable']),
    openAuditsByVerdict: CatalogOverviewResponse._read_openAuditsByVerdict(
      json['openAuditsByVerdict'],
    ),
    wearProfiled: CatalogOverviewResponse._read_wearProfiled(
      json['wearProfiled'],
    ),
    wearProfilable: CatalogOverviewResponse._read_wearProfilable(
      json['wearProfilable'],
    ),
    additionalProperties:
        CatalogOverviewResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogOverviewResponse._readExtras(
            CatalogOverviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogOverviewResponseToJson(
  CatalogOverviewResponse instance,
) => <String, dynamic>{
  'products': ?CatalogOverviewResponse._write_products(instance.products),
  'enriched': ?CatalogOverviewResponse._write_enriched(instance.enriched),
  'embedded': ?CatalogOverviewResponse._write_embedded(instance.embedded),
  'missingEmbedding': ?CatalogOverviewResponse._write_missingEmbedding(
    instance.missingEmbedding,
  ),
  'retired': ?CatalogOverviewResponse._write_retired(instance.retired),
  'audited': ?CatalogOverviewResponse._write_audited(instance.audited),
  'auditable': ?CatalogOverviewResponse._write_auditable(instance.auditable),
  'openAuditsByVerdict': ?CatalogOverviewResponse._write_openAuditsByVerdict(
    instance.openAuditsByVerdict,
  ),
  'wearProfiled': ?CatalogOverviewResponse._write_wearProfiled(
    instance.wearProfiled,
  ),
  'wearProfilable': ?CatalogOverviewResponse._write_wearProfilable(
    instance.wearProfilable,
  ),
};
