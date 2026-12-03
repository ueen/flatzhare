// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_split_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedSplitRequest _$FixedSplitRequestFromJson(Map<String, dynamic> json) =>
    _FixedSplitRequest(
      split: CostSplit.fromJson(json['split'] as Map<String, dynamic>),
      bufferCents: (json['buffer_cents'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$FixedSplitRequestToJson(_FixedSplitRequest instance) =>
    <String, dynamic>{
      'split': instance.split.toJson(),
      'buffer_cents': instance.bufferCents,
    };
