// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'nullable_date.dart';
import 'tally_count.dart';
import 'tally_period.dart';

part 'tally.freezed.dart';
part 'tally.g.dart';

@Freezed()
abstract class Tally with _$Tally {
  const factory Tally({
    required String id,
    required String name,
    required TallyPeriod period,

    /// True: a window that moves on every day (week: the same weekday a week ago drops out) or every Monday (month: the week a month ago drops out). False: calendar weeks or months that start again at zero.
    required bool rolling,
    @JsonKey(name: 'period_start') required Date periodStart,
    @JsonKey(name: 'period_end') required Date periodEnd,

    /// From `period_start` to `period_end` (a later `period_start` than the window when it was reset since); every current member (also with 0), plus people who left but have strokes.
    required List<TallyCount> counts,

    /// The same stretch just before, for "last week" / "last month"; only people with strokes.
    @JsonKey(name: 'previous_counts') required List<TallyCount> previousCounts,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
    @JsonKey(name: 'reset_on') NullableDate? resetOn,
  }) = _Tally;

  factory Tally.fromJson(Map<String, Object?> json) => _$TallyFromJson(json);
}
