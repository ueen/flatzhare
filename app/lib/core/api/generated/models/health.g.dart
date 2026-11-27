// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Health _$HealthFromJson(Map<String, dynamic> json) => _Health(
  status: json['status'] as String,
  apiVersion: json['api_version'] as String,
  minAppVersion: json['min_app_version'] as String,
);

Map<String, dynamic> _$HealthToJson(_Health instance) => <String, dynamic>{
  'status': instance.status,
  'api_version': instance.apiVersion,
  'min_app_version': instance.minAppVersion,
};
