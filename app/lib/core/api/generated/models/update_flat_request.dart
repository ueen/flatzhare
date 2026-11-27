// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_flat_request.freezed.dart';
part 'update_flat_request.g.dart';

@Freezed()
abstract class UpdateFlatRequest with _$UpdateFlatRequest {
  const factory UpdateFlatRequest({required String name}) = _UpdateFlatRequest;

  factory UpdateFlatRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateFlatRequestFromJson(json);
}
