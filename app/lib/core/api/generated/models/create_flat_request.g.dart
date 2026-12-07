// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_flat_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateFlatRequest _$CreateFlatRequestFromJson(Map<String, dynamic> json) =>
    _CreateFlatRequest(
      join: json['join'] as String,
      name: json['name'] as String,
      memberName: json['member_name'] as String,
      flatmates: (json['flatmates'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$CreateFlatRequestToJson(_CreateFlatRequest instance) =>
    <String, dynamic>{
      'join': instance.join,
      'name': instance.name,
      'member_name': instance.memberName,
      'flatmates': instance.flatmates,
    };
