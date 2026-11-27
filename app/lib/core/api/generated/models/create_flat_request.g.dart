// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_flat_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateFlatRequest _$CreateFlatRequestFromJson(Map<String, dynamic> json) =>
    _CreateFlatRequest(
      flatName: json['flat_name'] as String,
      memberName: json['member_name'] as String,
    );

Map<String, dynamic> _$CreateFlatRequestToJson(_CreateFlatRequest instance) =>
    <String, dynamic>{
      'flat_name': instance.flatName,
      'member_name': instance.memberName,
    };
