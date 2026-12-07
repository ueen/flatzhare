// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_request.dart';

part 'vault_requests.freezed.dart';
part 'vault_requests.g.dart';

@Freezed()
abstract class VaultRequests with _$VaultRequests {
  const factory VaultRequests({required List<VaultRequest> requests}) =
      _VaultRequests;

  factory VaultRequests.fromJson(Map<String, Object?> json) =>
      _$VaultRequestsFromJson(json);
}
