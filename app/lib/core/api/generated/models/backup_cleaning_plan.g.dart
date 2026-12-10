// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_cleaning_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupCleaningPlan _$BackupCleaningPlanFromJson(Map<String, dynamic> json) =>
    _BackupCleaningPlan(
      name: json['name'] as String,
      mode: CleaningMode.fromJson(json['mode'] as String),
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => BackupCleaningTask.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$BackupCleaningPlanToJson(_BackupCleaningPlan instance) =>
    <String, dynamic>{
      'name': instance.name,
      'mode': instance.mode.toJson(),
      'tasks': instance.tasks.map((e) => e.toJson()).toList(),
    };
