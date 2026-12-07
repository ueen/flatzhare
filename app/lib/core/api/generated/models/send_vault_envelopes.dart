// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'sealed_box.dart';

part 'send_vault_envelopes.freezed.dart';
part 'send_vault_envelopes.g.dart';

@Freezed()
abstract class SendVaultEnvelopes with _$SendVaultEnvelopes {
  const factory SendVaultEnvelopes({
    /// The flat info sealed to each device (purpose `info`); at most 256 KB each.
    required List<SealedBox> envelopes,

    /// The request this answers, if any.
    @JsonKey(name: 'request_id') String? requestId,
  }) = _SendVaultEnvelopes;

  factory SendVaultEnvelopes.fromJson(Map<String, Object?> json) =>
      _$SendVaultEnvelopesFromJson(json);
}
