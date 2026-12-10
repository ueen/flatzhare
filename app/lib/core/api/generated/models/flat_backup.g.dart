// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flat_backup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FlatBackup _$FlatBackupFromJson(Map<String, dynamic> json) => _FlatBackup(
  format: json['format'] as String,
  version: (json['version'] as num).toInt(),
  members: (json['members'] as List<dynamic>)
      .map((e) => BackupMember.fromJson(e as Map<String, dynamic>))
      .toList(),
  exportedAt: json['exported_at'] == null
      ? null
      : DateTime.parse(json['exported_at'] as String),
  flat: json['flat'] == null
      ? null
      : BackupFlat.fromJson(json['flat'] as Map<String, dynamic>),
  todos: (json['todos'] as List<dynamic>?)
      ?.map((e) => BackupTodo.fromJson(e as Map<String, dynamic>))
      .toList(),
  cleaning: json['cleaning'] == null
      ? null
      : BackupCleaning.fromJson(json['cleaning'] as Map<String, dynamic>),
  money: json['money'] == null
      ? null
      : BackupMoney.fromJson(json['money'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FlatBackupToJson(_FlatBackup instance) =>
    <String, dynamic>{
      'format': instance.format,
      'version': instance.version,
      'members': instance.members.map((e) => e.toJson()).toList(),
      'exported_at': instance.exportedAt?.toIso8601String(),
      'flat': instance.flat?.toJson(),
      'todos': instance.todos?.map((e) => e.toJson()).toList(),
      'cleaning': instance.cleaning?.toJson(),
      'money': instance.money?.toJson(),
    };
