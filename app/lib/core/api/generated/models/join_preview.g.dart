// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JoinPreview _$JoinPreviewFromJson(Map<String, dynamic> json) => _JoinPreview(
  flatName: json['flat_name'] as String,
  members: (json['members'] as List<dynamic>)
      .map((e) => JoinMember.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$JoinPreviewToJson(_JoinPreview instance) =>
    <String, dynamic>{
      'flat_name': instance.flatName,
      'members': instance.members.map((e) => e.toJson()).toList(),
    };
