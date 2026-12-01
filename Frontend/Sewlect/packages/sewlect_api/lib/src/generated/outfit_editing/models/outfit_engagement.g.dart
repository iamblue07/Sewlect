// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_engagement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OutfitEngagement _$OutfitEngagementFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['likeCount', 'likedByViewer', 'savedByViewer'],
    disallowNullValues: const ['likeCount', 'likedByViewer', 'savedByViewer'],
  );
  return OutfitEngagement(
    likeCount: OutfitEngagement._read_likeCount(json['likeCount']),
    likedByViewer: json['likedByViewer'] as bool,
    savedByViewer: json['savedByViewer'] as bool,
    additionalProperties:
        OutfitEngagement._extras(json, 'additionalProperties') == null
        ? const {}
        : OutfitEngagement._readExtras(
            OutfitEngagement._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OutfitEngagementToJson(OutfitEngagement instance) =>
    <String, dynamic>{
      'likeCount': ?OutfitEngagement._write_likeCount(instance.likeCount),
      'likedByViewer': instance.likedByViewer,
      'savedByViewer': instance.savedByViewer,
    };
