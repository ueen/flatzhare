// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_box.dart';
import 'vault_key.dart';

part 'sealed_box.freezed.dart';
part 'sealed_box.g.dart';

@Freezed()
abstract class SealedBox with _$SealedBox {
  const factory SealedBox({
    /// The recipient device.
    @JsonKey(name: 'device_id') required String deviceId,
    required VaultKey ephemeral,
    required VaultBox box,
  }) = _SealedBox;

  factory SealedBox.fromJson(Map<String, Object?> json) =>
      _$SealedBoxFromJson(json);
}
