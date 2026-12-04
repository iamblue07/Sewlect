// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StylistStatusResponse _$StylistStatusResponseFromJson(
  Map<String, dynamic> json,
) => StylistStatusResponse(
  pausedUntil: StylistStatusResponse._read_pausedUntil(json['pausedUntil']),
  additionalProperties:
      StylistStatusResponse._extras(json, 'additionalProperties') == null
      ? const {}
      : StylistStatusResponse._readExtras(
          StylistStatusResponse._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$StylistStatusResponseToJson(
  StylistStatusResponse instance,
) => <String, dynamic>{
  'pausedUntil': ?StylistStatusResponse._write_pausedUntil(
    instance.pausedUntil,
  ),
};
