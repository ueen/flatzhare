// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_member.freezed.dart';
part 'backup_member.g.dart';

@Freezed()
abstract class BackupMember with _$BackupMember {
  const factory BackupMember({
    required String id,
    required String name,

    /// A former member, kept because an expense, settlement or to-do refers to them.
    @Default(false) bool left,
  }) = _BackupMember;

  factory BackupMember.fromJson(Map<String, Object?> json) =>
      _$BackupMemberFromJson(json);
}
