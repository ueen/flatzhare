// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'task_schedule.dart';

part 'cleaning_task_input.freezed.dart';
part 'cleaning_task_input.g.dart';

@Freezed()
abstract class CleaningTaskInput with _$CleaningTaskInput {
  const factory CleaningTaskInput({
    required String name,
    required TaskSchedule schedule,
    @Default(1) int weight,
    @JsonKey(name: 'every_weeks') @Default(1) int everyWeeks,

    /// An existing task of this plan; null or missing adds a task.
    String? id,

    /// Required for `interval`.
    @JsonKey(name: 'interval_days') int? intervalDays,

    /// Required for `weekdays`.
    List<int>? weekdays,

    /// Sets the next due date (for `weekdays`: the first matching day on or after it; it also.
    /// starts the week count). Not in the past. Missing: today for a new task; an existing task.
    /// keeps its due date unless its schedule changes.
    ///
    @JsonKey(name: 'next_due') Date? nextDue,
  }) = _CleaningTaskInput;

  factory CleaningTaskInput.fromJson(Map<String, Object?> json) =>
      _$CleaningTaskInputFromJson(json);
}
