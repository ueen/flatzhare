// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'backup_cleaning.dart';
import 'backup_flat.dart';
import 'backup_member.dart';
import 'backup_money.dart';
import 'backup_todo.dart';

part 'flat_backup.freezed.dart';
part 'flat_backup.g.dart';

/// A whole-flat backup file (`format` flatzhare-backup). Member ids are only labels within the file.
@Freezed()
abstract class FlatBackup with _$FlatBackup {
  const factory FlatBackup({
    required String format,
    required int version,
    required List<BackupMember> members,
    @JsonKey(name: 'exported_at') DateTime? exportedAt,
    BackupFlat? flat,
    List<BackupTodo>? todos,
    BackupCleaning? cleaning,
    BackupMoney? money,
  }) = _FlatBackup;

  factory FlatBackup.fromJson(Map<String, Object?> json) =>
      _$FlatBackupFromJson(json);
}
