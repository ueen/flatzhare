// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_todo_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MoveTodoRequest _$MoveTodoRequestFromJson(Map<String, dynamic> json) =>
    _MoveTodoRequest(sortAt: DateTime.parse(json['sort_at'] as String));

Map<String, dynamic> _$MoveTodoRequestToJson(_MoveTodoRequest instance) =>
    <String, dynamic>{'sort_at': instance.sortAt.toIso8601String()};
