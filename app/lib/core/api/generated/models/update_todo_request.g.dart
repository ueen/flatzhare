// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_todo_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateTodoRequest _$UpdateTodoRequestFromJson(Map<String, dynamic> json) =>
    _UpdateTodoRequest(
      text: json['text'] as String,
      priority: json['priority'] as bool,
      assigneeId: json['assignee_id'] as String?,
      done: json['done'] as bool,
    );

Map<String, dynamic> _$UpdateTodoRequestToJson(_UpdateTodoRequest instance) =>
    <String, dynamic>{
      'text': instance.text,
      'priority': instance.priority,
      'assignee_id': instance.assigneeId,
      'done': instance.done,
    };
