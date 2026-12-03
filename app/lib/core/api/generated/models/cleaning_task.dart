// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'nullable_date.dart';
import 'task_state.dart';

part 'cleaning_task.freezed.dart';
part 'cleaning_task.g.dart';

/// When it is due: with only `interval_days`, that many days after it was last done. With only.
/// `weekday`, every week on that day. With both, on a fixed grid that starts on that weekday.
/// and steps `interval_days` days (e.g. Sunday, then every 14 days).
///
@Freezed()
abstract class CleaningTask with _$CleaningTask {
  const factory CleaningTask({
    required String id,
    required String name,

    /// A quick task; counts a third of a normal one for fairness.
    required bool small,

    /// ISO weekday (1 = Monday … 7 = Sunday).
    required int? weekday,
    @JsonKey(name: 'interval_days') required int? intervalDays,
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
