// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tally_count.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TallyCount _$TallyCountFromJson(Map<String, dynamic> json) => _TallyCount(
  memberId: json['member_id'] as String,
  count: (json['count'] as num).toInt(),
);

Map<String, dynamic> _$TallyCountToJson(_TallyCount instance) =>
    <String, dynamic>{'member_id': instance.memberId, 'count': instance.count};
