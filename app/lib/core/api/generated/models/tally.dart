// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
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
    @JsonKey(name: 'period_start') required Date periodStart,
    @JsonKey(name: 'period_end') required Date periodEnd,

    /// This period; every current member (also with 0), plus people who left but have strokes.
    required List<TallyCount> counts,

    /// The period before, for "last week" / "last month"; only people with strokes.
    @JsonKey(name: 'previous_counts') required List<TallyCount> previousCounts,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _Tally;

  factory Tally.fromJson(Map<String, Object?> json) => _$TallyFromJson(json);
}
