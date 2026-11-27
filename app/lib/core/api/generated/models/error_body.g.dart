// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ErrorBody _$ErrorBodyFromJson(Map<String, dynamic> json) => _ErrorBody(
  error: ErrorDetail.fromJson(json['error'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ErrorBodyToJson(_ErrorBody instance) =>
    <String, dynamic>{'error': instance.error.toJson()};
