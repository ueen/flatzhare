// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'backup_cleaning_plan.dart';
import 'backup_tally.dart';

part 'backup_cleaning.freezed.dart';
part 'backup_cleaning.g.dart';

@Freezed()
abstract class BackupCleaning with _$BackupCleaning {
  const factory BackupCleaning({
    List<BackupCleaningPlan>? plans,
    List<BackupTally>? tallies,
  }) = _BackupCleaning;

  factory BackupCleaning.fromJson(Map<String, Object?> json) =>
      _$BackupCleaningFromJson(json);
}
