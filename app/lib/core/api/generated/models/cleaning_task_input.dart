// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';

part 'cleaning_task_input.freezed.dart';
part 'cleaning_task_input.g.dart';

/// Set `weekday`, `interval_days`, or both (see `CleaningTask`).
@Freezed()
abstract class CleaningTaskInput with _$CleaningTaskInput {
  const factory CleaningTaskInput({
    required String name,
    @Default(false) bool small,

    /// An existing task of this plan; null or missing adds a task.
    String? id,
    int? weekday,
    @JsonKey(name: 'interval_days') int? intervalDays,

    /// Sets the next due date (with a weekday: the first such day on or after it, which also.
    /// starts the grid). Not in the past. Missing: today for a new task (or the next weekday);.
    /// an existing task keeps its due date unless its schedule changes.
    ///
    @JsonKey(name: 'next_due') Date? nextDue,
  }) = _CleaningTaskInput;

  factory CleaningTaskInput.fromJson(Map<String, Object?> json) =>
      _$CleaningTaskInputFromJson(json);
}
