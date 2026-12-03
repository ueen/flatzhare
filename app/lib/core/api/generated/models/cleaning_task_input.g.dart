// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_task_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningTaskInput _$CleaningTaskInputFromJson(Map<String, dynamic> json) =>
    _CleaningTaskInput(
      name: json['name'] as String,
      schedule: TaskSchedule.fromJson(json['schedule'] as String),
      weight: (json['weight'] as num?)?.toInt() ?? 1,
      everyWeeks: (json['every_weeks'] as num?)?.toInt() ?? 1,
      id: json['id'] as String?,
      intervalDays: (json['interval_days'] as num?)?.toInt(),
      weekdays: (json['weekdays'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      nextDue: json['next_due'] as String?,
    );

Map<String, dynamic> _$CleaningTaskInputToJson(_CleaningTaskInput instance) =>
    <String, dynamic>{
      'name': instance.name,
      'schedule': instance.schedule.toJson(),
      'weight': instance.weight,
      'every_weeks': instance.everyWeeks,
      'id': instance.id,
      'interval_days': instance.intervalDays,
      'weekdays': instance.weekdays,
      'next_due': instance.nextDue,
    };
