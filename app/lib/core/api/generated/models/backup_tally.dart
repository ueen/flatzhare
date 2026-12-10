// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'tally_period.dart';

part 'backup_tally.freezed.dart';
part 'backup_tally.g.dart';

@Freezed()
abstract class BackupTally with _$BackupTally {
  const factory BackupTally({
    required String name,
    required TallyPeriod period,
    @Default(true) bool rolling,
  }) = _BackupTally;

  factory BackupTally.fromJson(Map<String, Object?> json) =>
      _$BackupTallyFromJson(json);
}
