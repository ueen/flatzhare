// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cleaning_history_entry.dart';
import 'cleaning_share.dart';
import 'date.dart';
import 'person.dart';

part 'cleaning_history.freezed.dart';
part 'cleaning_history.g.dart';

@Freezed()
abstract class CleaningHistory with _$CleaningHistory {
  const factory CleaningHistory({
    /// First day covered.
    required Date from,

    /// Last day covered (today).
    required Date to,

    /// Newest first, at most 500.
    required List<CleaningHistoryEntry> entries,

    /// One per member who did a task or was home while one was done.
    required List<CleaningShare> shares,

    /// Everyone who was ever in the flat, for names of past doers.
    required List<Person> people,
  }) = _CleaningHistory;

  factory CleaningHistory.fromJson(Map<String, Object?> json) =>
      _$CleaningHistoryFromJson(json);
}
