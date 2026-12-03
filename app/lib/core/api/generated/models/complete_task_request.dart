// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'complete_task_request.freezed.dart';
part 'complete_task_request.g.dart';

@Freezed()
abstract class CompleteTaskRequest with _$CompleteTaskRequest {
  const factory CompleteTaskRequest({
    /// Who did it; default the caller.
    @JsonKey(name: 'member_id') String? memberId,
  }) = _CompleteTaskRequest;

  factory CompleteTaskRequest.fromJson(Map<String, Object?> json) =>
      _$CompleteTaskRequestFromJson(json);
}
