// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo.freezed.dart';
part 'todo.g.dart';

@Freezed()
abstract class Todo with _$Todo {
  const factory Todo({
    required String id,
    required String text,

    /// Priority to-dos are listed first.
    required bool priority,

    /// The member who added it (null once that member left the flat).
    @JsonKey(name: 'created_by') required String? createdBy,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'done_at') required DateTime? doneAt,

    /// The member who ticked it off (null once that member left the flat).
    @JsonKey(name: 'done_by') required String? doneBy,

    /// Set when someone moved the to-do by hand; it then sorts here instead of coming back to the top every week. Millisecond precision.
    @JsonKey(name: 'sort_at') required DateTime? sortAt,
    required int version,
  }) = _Todo;

  factory Todo.fromJson(Map<String, Object?> json) => _$TodoFromJson(json);
}
