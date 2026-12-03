// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_plan_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningPlanRequest _$CleaningPlanRequestFromJson(Map<String, dynamic> json) =>
    _CleaningPlanRequest(
      name: json['name'] as String,
      mode: CleaningMode.fromJson(json['mode'] as String),
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => CleaningTaskInput.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CleaningPlanRequestToJson(
  _CleaningPlanRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'mode': instance.mode.toJson(),
  'tasks': instance.tasks.map((e) => e.toJson()).toList(),
};
