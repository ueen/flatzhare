// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_key.dart';
import 'vault_request_status.dart';

part 'vault_request.freezed.dart';
part 'vault_request.g.dart';

@Freezed()
abstract class VaultRequest with _$VaultRequest {
  const factory VaultRequest({
    required String id,

    /// Who asks.
    @JsonKey(name: 'member_id') required String memberId,
    @JsonKey(name: 'device_id') required String deviceId,
    required VaultKey pubkey,
    required VaultRequestStatus status,

    /// The member who answered or declined.
    @JsonKey(name: 'closed_by') required String? closedBy,
    required VaultKey? ephemeral,

    /// The address box sealed to the caller's device, if any.
    required String? box,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _VaultRequest;

  factory VaultRequest.fromJson(Map<String, Object?> json) =>
      _$VaultRequestFromJson(json);
}
