// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_cleaning_task.freezed.dart';
part 'backup_cleaning_task.g.dart';

@Freezed()
abstract class BackupCleaningTask with _$BackupCleaningTask {
  const factory BackupCleaningTask({
    required String name,
    int? weekday,
    @JsonKey(name: 'interval_days') int? intervalDays,
    @Default(false) bool small,
  }) = _BackupCleaningTask;

  factory BackupCleaningTask.fromJson(Map<String, Object?> json) =>
      _$BackupCleaningTaskFromJson(json);
}
