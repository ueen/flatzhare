// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_history_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningHistoryEntry _$CleaningHistoryEntryFromJson(
  Map<String, dynamic> json,
) => _CleaningHistoryEntry(
  id: json['id'] as String,
  planName: json['plan_name'] as String,
  taskName: json['task_name'] as String,
  memberId: json['member_id'] as String,
  doneOn: json['done_on'] as String,
  small: json['small'] as bool,
  forMemberId: json['for_member_id'] as String?,
);

Map<String, dynamic> _$CleaningHistoryEntryToJson(
  _CleaningHistoryEntry instance,
) => <String, dynamic>{
  'id': instance.id,
  'plan_name': instance.planName,
  'task_name': instance.taskName,
  'member_id': instance.memberId,
  'done_on': instance.doneOn,
  'small': instance.small,
  'for_member_id': instance.forMemberId,
};
