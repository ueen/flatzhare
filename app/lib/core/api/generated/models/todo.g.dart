// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Todo _$TodoFromJson(Map<String, dynamic> json) => _Todo(
  id: json['id'] as String,
  text: json['text'] as String,
  priority: json['priority'] as bool,
  assigneeId: json['assignee_id'] as String?,
  createdBy: json['created_by'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  doneAt: json['done_at'] == null
      ? null
      : DateTime.parse(json['done_at'] as String),
  doneBy: json['done_by'] as String?,
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$TodoToJson(_Todo instance) => <String, dynamic>{
  'id': instance.id,
  'text': instance.text,
  'priority': instance.priority,
  'assignee_id': instance.assigneeId,
  'created_by': instance.createdBy,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'done_at': instance.doneAt?.toIso8601String(),
  'done_by': instance.doneBy,
  'version': instance.version,
};
