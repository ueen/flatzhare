// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupMember _$BackupMemberFromJson(Map<String, dynamic> json) =>
    _BackupMember(
      id: json['id'] as String,
      name: json['name'] as String,
      left: json['left'] as bool? ?? false,
    );

Map<String, dynamic> _$BackupMemberToJson(_BackupMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'left': instance.left,
    };
