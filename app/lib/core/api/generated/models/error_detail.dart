// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'error_detail.freezed.dart';
part 'error_detail.g.dart';

@Freezed()
abstract class ErrorDetail with _$ErrorDetail {
  const factory ErrorDetail({
    /// Machine-readable code, e.g. unauthorized, not_found, validation_failed, conflict, code_taken, key_taken, no_device, own_request, request_closed, rate_limited, name_taken, name_unclaimed, app_update_required, server_error.
    required String code,

    /// Human-readable message (English).
    required String message,

    /// For validation_failed and name_taken, the offending field.
    String? field,

    /// For app_update_required, the minimum supported app version.
    @JsonKey(name: 'min_app_version') String? minAppVersion,
  }) = _ErrorDetail;

  factory ErrorDetail.fromJson(Map<String, Object?> json) =>
      _$ErrorDetailFromJson(json);
}
