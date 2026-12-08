// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JoinMember _$JoinMemberFromJson(Map<String, dynamic> json) => _JoinMember(
  id: json['id'] as String,
  name: json['name'] as String,
  joined: json['joined'] as bool,
);

Map<String, dynamic> _$JoinMemberToJson(_JoinMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'joined': instance.joined,
    };
