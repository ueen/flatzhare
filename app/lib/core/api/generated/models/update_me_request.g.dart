// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_me_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateMeRequest _$UpdateMeRequestFromJson(Map<String, dynamic> json) =>
    _UpdateMeRequest(
      name: json['name'] as String?,
      status: json['status'] == null
          ? null
          : MemberStatus.fromJson(json['status'] as String),
      awayFrom: json['away_from'] as String?,
      awayUntil: json['away_until'] as String?,
    );

Map<String, dynamic> _$UpdateMeRequestToJson(_UpdateMeRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'status': instance.status?.toJson(),
      'away_from': instance.awayFrom,
      'away_until': instance.awayUntil,
    };
