// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_vault_envelopes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SendVaultEnvelopes _$SendVaultEnvelopesFromJson(Map<String, dynamic> json) =>
    _SendVaultEnvelopes(
      envelopes: (json['envelopes'] as List<dynamic>)
          .map((e) => SealedBox.fromJson(e as Map<String, dynamic>))
          .toList(),
      requestId: json['request_id'] as String?,
    );

Map<String, dynamic> _$SendVaultEnvelopesToJson(_SendVaultEnvelopes instance) =>
    <String, dynamic>{
      'envelopes': instance.envelopes.map((e) => e.toJson()).toList(),
      'request_id': instance.requestId,
    };
