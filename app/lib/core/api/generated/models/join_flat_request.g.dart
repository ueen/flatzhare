// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_flat_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JoinFlatRequest _$JoinFlatRequestFromJson(Map<String, dynamic> json) =>
    _JoinFlatRequest(
      join: json['join'] as String,
      memberId: json['member_id'] as String?,
      memberName: json['member_name'] as String?,
    );

Map<String, dynamic> _$JoinFlatRequestToJson(_JoinFlatRequest instance) =>
    <String, dynamic>{
      'join': instance.join,
      'member_id': instance.memberId,
      'member_name': instance.memberName,
    };
