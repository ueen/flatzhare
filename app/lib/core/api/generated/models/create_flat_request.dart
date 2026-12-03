// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_flat_request.freezed.dart';
part 'create_flat_request.g.dart';

@Freezed()
abstract class CreateFlatRequest with _$CreateFlatRequest {
  const factory CreateFlatRequest({
    /// A code from reserveFlatCode.
    required String code,

    /// The flat's display name.
    required String name,
    @JsonKey(name: 'member_name') required String memberName,

    /// Names of the other flatmates; they join later by picking their name.
    List<String>? flatmates,
  }) = _CreateFlatRequest;

  factory CreateFlatRequest.fromJson(Map<String, Object?> json) =>
      _$CreateFlatRequestFromJson(json);
}
