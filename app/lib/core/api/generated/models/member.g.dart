// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Member _$MemberFromJson(Map<String, dynamic> json) => _Member(
  id: json['id'] as String,
  name: json['name'] as String,
  status: MemberStatus.fromJson(json['status'] as String),
  awayFrom: json['away_from'] as String?,
  awayUntil: json['away_until'] as String?,
  joined: json['joined'] as bool,
  logins: (json['logins'] as num).toInt(),
  joinedAt: DateTime.parse(json['joined_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$MemberToJson(_Member instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'status': instance.status.toJson(),
  'away_from': instance.awayFrom,
  'away_until': instance.awayUntil,
  'joined': instance.joined,
  'logins': instance.logins,
  'joined_at': instance.joinedAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'version': instance.version,
};
