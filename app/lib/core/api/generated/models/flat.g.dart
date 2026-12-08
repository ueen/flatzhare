// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Flat _$FlatFromJson(Map<String, dynamic> json) => _Flat(
  id: json['id'] as String,
  name: json['name'] as String,
  codeRev: (json['code_rev'] as num).toInt(),
  deletion: json['deletion'] == null
      ? null
      : FlatDeletion.fromJson(json['deletion'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$FlatToJson(_Flat instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code_rev': instance.codeRev,
  'deletion': instance.deletion?.toJson(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'version': instance.version,
};
