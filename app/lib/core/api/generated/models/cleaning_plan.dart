// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cleaning_mode.dart';
import 'cleaning_task.dart';

part 'cleaning_plan.freezed.dart';
part 'cleaning_plan.g.dart';

@Freezed()
abstract class CleaningPlan with _$CleaningPlan {
  const factory CleaningPlan({
    required String id,
    required String name,
    required CleaningMode mode,

    /// In the order of the plan; it doesn't change when a task is done.
    required List<CleaningTask> tasks,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Changes when the plan or its task list is edited (not when a task is done).
    required int version,
  }) = _CleaningPlan;

  factory CleaningPlan.fromJson(Map<String, Object?> json) =>
      _$CleaningPlanFromJson(json);
}
