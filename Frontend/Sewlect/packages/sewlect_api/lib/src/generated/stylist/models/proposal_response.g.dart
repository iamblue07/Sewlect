// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proposal_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProposalResponse _$ProposalResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'summary'],
    disallowNullValues: const ['title', 'summary'],
  );
  return ProposalResponse(
    title: json['title'] as String,
    summary: json['summary'] as String,
    additionalProperties:
        ProposalResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ProposalResponse._readExtras(
            ProposalResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProposalResponseToJson(ProposalResponse instance) =>
    <String, dynamic>{'title': instance.title, 'summary': instance.summary};
