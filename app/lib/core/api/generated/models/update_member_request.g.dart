// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_member_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateMemberRequest _$UpdateMemberRequestFromJson(Map<String, dynamic> json) =>
    _UpdateMemberRequest(
      name: json['name'] as String?,
      status: json['status'] == null
          ? null
          : MemberStatus.fromJson(json['status'] as String),
      awayFrom: json['away_from'] as String?,
      awayUntil: json['away_until'] as String?,
    );

Map<String, dynamic> _$UpdateMemberRequestToJson(
  _UpdateMemberRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'status': instance.status?.toJson(),
  'away_from': instance.awayFrom,
  'away_until': instance.awayUntil,
};
