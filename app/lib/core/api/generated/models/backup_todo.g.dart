// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_todo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupTodo _$BackupTodoFromJson(Map<String, dynamic> json) => _BackupTodo(
  text: json['text'] as String,
  createdBy: json['created_by'] as String?,
  priority: json['priority'] as bool? ?? false,
);

Map<String, dynamic> _$BackupTodoToJson(_BackupTodo instance) =>
    <String, dynamic>{
      'text': instance.text,
      'created_by': instance.createdBy,
      'priority': instance.priority,
    };
