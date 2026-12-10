// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'backup_cleaning_task.dart';
import 'cleaning_mode.dart';

part 'backup_cleaning_plan.freezed.dart';
part 'backup_cleaning_plan.g.dart';

@Freezed()
abstract class BackupCleaningPlan with _$BackupCleaningPlan {
  const factory BackupCleaningPlan({
    required String name,
    required CleaningMode mode,
    required List<BackupCleaningTask> tasks,
  }) = _BackupCleaningPlan;

  factory BackupCleaningPlan.fromJson(Map<String, Object?> json) =>
      _$BackupCleaningPlanFromJson(json);
}
