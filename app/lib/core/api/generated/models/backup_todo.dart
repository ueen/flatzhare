// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_todo.freezed.dart';
part 'backup_todo.g.dart';

@Freezed()
abstract class BackupTodo with _$BackupTodo {
  const factory BackupTodo({
    required String text,
    @JsonKey(name: 'created_by') String? createdBy,
    @Default(false) bool priority,
  }) = _BackupTodo;

  factory BackupTodo.fromJson(Map<String, Object?> json) =>
      _$BackupTodoFromJson(json);
}
