// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';

part 'cleaning_history_entry.freezed.dart';
part 'cleaning_history_entry.g.dart';

@Freezed()
abstract class CleaningHistoryEntry with _$CleaningHistoryEntry {
  const factory CleaningHistoryEntry({
    /// The completion id.
    required String id,
    @JsonKey(name: 'plan_name') required String planName,
    @JsonKey(name: 'task_name') required String taskName,

    /// Who did it.
    @JsonKey(name: 'member_id') required String memberId,
    @JsonKey(name: 'done_on') required Date doneOn,

    /// A small task (counts a third).
    required bool small,

    /// Rotation only, set when someone did a task assigned to another member.
    @JsonKey(name: 'for_member_id') String? forMemberId,
  }) = _CleaningHistoryEntry;

  factory CleaningHistoryEntry.fromJson(Map<String, Object?> json) =>
      _$CleaningHistoryEntryFromJson(json);
}
