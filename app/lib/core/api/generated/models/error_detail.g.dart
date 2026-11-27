// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ErrorDetail _$ErrorDetailFromJson(Map<String, dynamic> json) => _ErrorDetail(
  code: json['code'] as String,
  message: json['message'] as String,
  field: json['field'] as String?,
  minAppVersion: json['min_app_version'] as String?,
);

Map<String, dynamic> _$ErrorDetailToJson(_ErrorDetail instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'field': instance.field,
      'min_app_version': instance.minAppVersion,
    };
