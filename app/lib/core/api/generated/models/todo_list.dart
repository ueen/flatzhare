// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'todo.dart';

part 'todo_list.freezed.dart';
part 'todo_list.g.dart';

@Freezed()
abstract class TodoList with _$TodoList {
  const factory TodoList({
    required List<Todo> items,

    /// Done to-dos are deleted this many days after they were ticked off.
    @JsonKey(name: 'done_retention_days') required int doneRetentionDays,
  }) = _TodoList;

  factory TodoList.fromJson(Map<String, Object?> json) =>
      _$TodoListFromJson(json);
}
