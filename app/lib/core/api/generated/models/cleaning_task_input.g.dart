// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_task_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningTaskInput _$CleaningTaskInputFromJson(Map<String, dynamic> json) =>
    _CleaningTaskInput(
      name: json['name'] as String,
      small: json['small'] as bool? ?? false,
      id: json['id'] as String?,
      weekday: (json['weekday'] as num?)?.toInt(),
      intervalDays: (json['interval_days'] as num?)?.toInt(),
      nextDue: json['next_due'] as String?,
    );

Map<String, dynamic> _$CleaningTaskInputToJson(_CleaningTaskInput instance) =>
    <String, dynamic>{
      'name': instance.name,
      'small': instance.small,
      'id': instance.id,
      'weekday': instance.weekday,
      'interval_days': instance.intervalDays,
      'next_due': instance.nextDue,
    };
