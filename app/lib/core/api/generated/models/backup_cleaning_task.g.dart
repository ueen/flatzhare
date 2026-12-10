// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_cleaning_task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupCleaningTask _$BackupCleaningTaskFromJson(Map<String, dynamic> json) =>
    _BackupCleaningTask(
      name: json['name'] as String,
      weekday: (json['weekday'] as num?)?.toInt(),
      intervalDays: (json['interval_days'] as num?)?.toInt(),
      small: json['small'] as bool? ?? false,
    );

Map<String, dynamic> _$BackupCleaningTaskToJson(_BackupCleaningTask instance) =>
    <String, dynamic>{
      'name': instance.name,
      'weekday': instance.weekday,
      'interval_days': instance.intervalDays,
      'small': instance.small,
    };
