// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_box.dart';
import 'vault_key.dart';

part 'vault_envelope.freezed.dart';
part 'vault_envelope.g.dart';

@Freezed()
abstract class VaultEnvelope with _$VaultEnvelope {
  const factory VaultEnvelope({
    required String id,
    @JsonKey(name: 'from_member_id') required String fromMemberId,
    required VaultKey ephemeral,
    required VaultBox box,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _VaultEnvelope;

  factory VaultEnvelope.fromJson(Map<String, Object?> json) =>
      _$VaultEnvelopeFromJson(json);
}
