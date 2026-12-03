// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tally_mark_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TallyMarkResult _$TallyMarkResultFromJson(Map<String, dynamic> json) =>
    _TallyMarkResult(
      markId: json['mark_id'] as String,
      tally: Tally.fromJson(json['tally'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TallyMarkResultToJson(_TallyMarkResult instance) =>
    <String, dynamic>{
      'mark_id': instance.markId,
      'tally': instance.tally.toJson(),
    };
