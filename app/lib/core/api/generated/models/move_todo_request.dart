// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'move_todo_request.freezed.dart';
part 'move_todo_request.g.dart';

@Freezed()
abstract class MoveTodoRequest with _$MoveTodoRequest {
  const factory MoveTodoRequest({
    /// Where the to-do sorts now (within ten years of today).
    @JsonKey(name: 'sort_at') required DateTime sortAt,
  }) = _MoveTodoRequest;

  factory MoveTodoRequest.fromJson(Map<String, Object?> json) =>
      _$MoveTodoRequestFromJson(json);
}
