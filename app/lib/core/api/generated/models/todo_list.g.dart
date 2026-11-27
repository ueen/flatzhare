// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TodoList _$TodoListFromJson(Map<String, dynamic> json) => _TodoList(
  items: (json['items'] as List<dynamic>)
      .map((e) => Todo.fromJson(e as Map<String, dynamic>))
      .toList(),
  doneRetentionDays: (json['done_retention_days'] as num).toInt(),
);

Map<String, dynamic> _$TodoListToJson(_TodoList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'done_retention_days': instance.doneRetentionDays,
};
