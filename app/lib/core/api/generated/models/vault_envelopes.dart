// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_envelope.dart';

part 'vault_envelopes.freezed.dart';
part 'vault_envelopes.g.dart';

@Freezed()
abstract class VaultEnvelopes with _$VaultEnvelopes {
  const factory VaultEnvelopes({required List<VaultEnvelope> envelopes}) =
      _VaultEnvelopes;

  factory VaultEnvelopes.fromJson(Map<String, Object?> json) =>
      _$VaultEnvelopesFromJson(json);
}
