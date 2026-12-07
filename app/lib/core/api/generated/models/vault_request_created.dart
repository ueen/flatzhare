// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_request_created.freezed.dart';
part 'vault_request_created.g.dart';

@Freezed()
abstract class VaultRequestCreated with _$VaultRequestCreated {
  const factory VaultRequestCreated({
    required String id,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _VaultRequestCreated;

  factory VaultRequestCreated.fromJson(Map<String, Object?> json) =>
      _$VaultRequestCreatedFromJson(json);
}
