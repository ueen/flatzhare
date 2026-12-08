// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flat_deletion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FlatDeletion _$FlatDeletionFromJson(Map<String, dynamic> json) =>
    _FlatDeletion(
      requestedBy: json['requested_by'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$FlatDeletionToJson(_FlatDeletion instance) =>
    <String, dynamic>{
      'requested_by': instance.requestedBy,
      'expires_at': instance.expiresAt.toIso8601String(),
    };
