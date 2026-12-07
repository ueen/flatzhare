// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultRequests _$VaultRequestsFromJson(Map<String, dynamic> json) =>
    _VaultRequests(
      requests: (json['requests'] as List<dynamic>)
          .map((e) => VaultRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VaultRequestsToJson(_VaultRequests instance) =>
    <String, dynamic>{
      'requests': instance.requests.map((e) => e.toJson()).toList(),
    };
