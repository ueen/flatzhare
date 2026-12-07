// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_envelopes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultEnvelopes _$VaultEnvelopesFromJson(Map<String, dynamic> json) =>
    _VaultEnvelopes(
      envelopes: (json['envelopes'] as List<dynamic>)
          .map((e) => VaultEnvelope.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VaultEnvelopesToJson(_VaultEnvelopes instance) =>
    <String, dynamic>{
      'envelopes': instance.envelopes.map((e) => e.toJson()).toList(),
    };
