// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_proposal_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConfirmProposalRequest _$ConfirmProposalRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['messageId'],
    disallowNullValues: const ['messageId'],
  );
  return ConfirmProposalRequest(
    messageId: json['messageId'] as String,
    additionalProperties:
        ConfirmProposalRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ConfirmProposalRequest._readExtras(
            ConfirmProposalRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConfirmProposalRequestToJson(
  ConfirmProposalRequest instance,
) => <String, dynamic>{'messageId': instance.messageId};
