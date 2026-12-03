// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'nullable_date.dart';
import 'task_schedule.dart';
import 'task_state.dart';

part 'cleaning_task.freezed.dart';
part 'cleaning_task.g.dart';

@Freezed()
abstract class CleaningTask with _$CleaningTask {
  const factory CleaningTask({
    required String id,
    required String name,

    /// Effort (1 = quick, 5 = big job). Drives fairness; the app shows it only in the plan editor.
    required int weight,
    required TaskSchedule schedule,

    /// For `interval`.
    @JsonKey(name: 'interval_days') required int? intervalDays,

    /// For `weekdays`; ISO weekdays, ascending. Empty for `interval`.
    required List<int> weekdays,

    /// For `weekdays`.
    @JsonKey(name: 'every_weeks') required int? everyWeeks,
    @JsonKey(name: 'due_on') required Date dueOn,
    required TaskState state,

    /// Rotation plans only; null when nobody is home.
    @JsonKey(name: 'assignee_id') required String? assigneeId,
    @JsonKey(name: 'last_done_on') required NullableDate lastDoneOn,

    /// May have left the flat since; see `people`.
    @JsonKey(name: 'last_done_by') required String? lastDoneBy,

    /// The latest "done", for undo.
    @JsonKey(name: 'last_completion_id') required String? lastCompletionId,
    required int version,
  }) = _CleaningTask;

  factory CleaningTask.fromJson(Map<String, Object?> json) =>
      _$CleaningTaskFromJson(json);
}
