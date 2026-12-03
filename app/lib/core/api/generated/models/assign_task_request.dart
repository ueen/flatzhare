// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'assign_task_request.freezed.dart';
part 'assign_task_request.g.dart';

@Freezed()
abstract class AssignTaskRequest with _$AssignTaskRequest {
  const factory AssignTaskRequest({
    @JsonKey(name: 'member_id') required String memberId,
  }) = _AssignTaskRequest;

  factory AssignTaskRequest.fromJson(Map<String, Object?> json) =>
      _$AssignTaskRequestFromJson(json);
}
