// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningTask _$CleaningTaskFromJson(Map<String, dynamic> json) =>
    _CleaningTask(
      id: json['id'] as String,
      name: json['name'] as String,
      weight: (json['weight'] as num).toInt(),
      schedule: TaskSchedule.fromJson(json['schedule'] as String),
      intervalDays: (json['interval_days'] as num?)?.toInt(),
      weekdays: (json['weekdays'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      everyWeeks: (json['every_weeks'] as num?)?.toInt(),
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
      'weight': instance.weight,
      'schedule': instance.schedule.toJson(),
      'interval_days': instance.intervalDays,
      'weekdays': instance.weekdays,
      'every_weeks': instance.everyWeeks,
      'due_on': instance.dueOn,
      'state': instance.state.toJson(),
      'assignee_id': instance.assigneeId,
      'last_done_on': instance.lastDoneOn,
      'last_done_by': instance.lastDoneBy,
      'last_completion_id': instance.lastCompletionId,
      'version': instance.version,
    };
