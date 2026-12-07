// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'sealed_box.dart';

part 'vault_request_create.freezed.dart';
part 'vault_request_create.g.dart';

@Freezed()
abstract class VaultRequestCreate with _$VaultRequestCreate {
  const factory VaultRequestCreate({
    /// The typed address sealed to each device (purpose `address`); at most 1 KB each.
    List<SealedBox>? boxes,
  }) = _VaultRequestCreate;

  factory VaultRequestCreate.fromJson(Map<String, Object?> json) =>
      _$VaultRequestCreateFromJson(json);
}
