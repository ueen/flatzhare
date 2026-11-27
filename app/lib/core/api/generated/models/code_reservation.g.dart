// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_reservation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CodeReservation _$CodeReservationFromJson(Map<String, dynamic> json) =>
    _CodeReservation(
      code: json['code'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$CodeReservationToJson(_CodeReservation instance) =>
    <String, dynamic>{
      'code': instance.code,
      'expires_at': instance.expiresAt.toIso8601String(),
    };
