// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_restore_result.freezed.dart';
part 'backup_restore_result.g.dart';

@Freezed()
abstract class BackupRestoreResult with _$BackupRestoreResult {
  const factory BackupRestoreResult({
    /// Members who were not in the flat yet (by name) and were added.
    @JsonKey(name: 'members_added') required int membersAdded,
    required int todos,
    @JsonKey(name: 'cleaning_plans') required int cleaningPlans,
    required int tallies,
    required int expenses,
    required int settlements,
    @JsonKey(name: 'fixed_costs') required int fixedCosts,
  }) = _BackupRestoreResult;

  factory BackupRestoreResult.fromJson(Map<String, Object?> json) =>
      _$BackupRestoreResultFromJson(json);
}
