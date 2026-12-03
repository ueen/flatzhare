// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tally_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TallyRequest _$TallyRequestFromJson(Map<String, dynamic> json) =>
    _TallyRequest(
      name: json['name'] as String,
      period: TallyPeriod.fromJson(json['period'] as String),
    );

Map<String, dynamic> _$TallyRequestToJson(_TallyRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'period': instance.period.toJson(),
    };
