// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'changes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Changes _$ChangesFromJson(Map<String, dynamic> json) => _Changes(
  cursor: (json['cursor'] as num).toInt(),
  changed: (json['changed'] as List<dynamic>)
      .map((e) => ChangeScope.fromJson(e as String))
      .toList(),
);

Map<String, dynamic> _$ChangesToJson(_Changes instance) => <String, dynamic>{
  'cursor': instance.cursor,
  'changed': instance.changed.map((e) => e.toJson()).toList(),
};
