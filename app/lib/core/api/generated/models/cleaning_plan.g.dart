// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningPlan _$CleaningPlanFromJson(Map<String, dynamic> json) =>
    _CleaningPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      mode: CleaningMode.fromJson(json['mode'] as String),
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => CleaningTask.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      version: (json['version'] as num).toInt(),
    );

Map<String, dynamic> _$CleaningPlanToJson(_CleaningPlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'mode': instance.mode.toJson(),
      'tasks': instance.tasks.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'version': instance.version,
    };
