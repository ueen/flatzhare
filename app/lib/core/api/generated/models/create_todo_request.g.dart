// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_todo_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateTodoRequest _$CreateTodoRequestFromJson(Map<String, dynamic> json) =>
    _CreateTodoRequest(
      text: json['text'] as String,
      assigneeId: json['assignee_id'] as String?,
      priority: json['priority'] as bool? ?? false,
    );

Map<String, dynamic> _$CreateTodoRequestToJson(_CreateTodoRequest instance) =>
    <String, dynamic>{
      'text': instance.text,
      'assignee_id': instance.assigneeId,
      'priority': instance.priority,
    };
