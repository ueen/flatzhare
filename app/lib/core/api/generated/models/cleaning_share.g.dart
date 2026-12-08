// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_share.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningShare _$CleaningShareFromJson(Map<String, dynamic> json) =>
    _CleaningShare(
      memberId: json['member_id'] as String,
      done: (json['done'] as num).toInt(),
      effort: (json['effort'] as num).toInt(),
      fairEffort: json['fair_effort'] as num,
    );

Map<String, dynamic> _$CleaningShareToJson(_CleaningShare instance) =>
    <String, dynamic>{
      'member_id': instance.memberId,
      'done': instance.done,
      'effort': instance.effort,
      'fair_effort': instance.fairEffort,
    };
