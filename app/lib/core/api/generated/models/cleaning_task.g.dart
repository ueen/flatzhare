// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningTask _$CleaningTaskFromJson(Map<String, dynamic> json) =>
    _CleaningTask(
      id: json['id'] as String,
      name: json['name'] as String,
      small: json['small'] as bool,
      weekday: (json['weekday'] as num?)?.toInt(),
      intervalDays: (json['interval_days'] as num?)?.toInt(),
      dueOn: json['due_on'] as String,
      state: TaskState.fromJson(json['state'] as String),
      assigneeId: json['assignee_id'] as String?,
      lastDoneOn: json['last_done_on'] as String?,
      lastDoneBy: json['last_done_by'] as String?,
      lastCompletionId: json['last_completion_id'] as String?,
      version: (json['version'] as num).toInt(),
    );

Map<String, dynamic> _$CleaningTaskToJson(_CleaningTask instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'small': instance.small,
      'weekday': instance.weekday,
      'interval_days': instance.intervalDays,
      'due_on': instance.dueOn,
      'state': instance.state.toJson(),
      'assignee_id': instance.assigneeId,
      'last_done_on': instance.lastDoneOn,
      'last_done_by': instance.lastDoneBy,
      'last_completion_id': instance.lastCompletionId,
      'version': instance.version,
    };
