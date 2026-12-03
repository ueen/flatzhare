// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cleaning_plan.dart';
import 'date.dart';
import 'person.dart';
import 'tally.dart';

part 'cleaning_overview.freezed.dart';
part 'cleaning_overview.g.dart';

@Freezed()
abstract class CleaningOverview with _$CleaningOverview {
  const factory CleaningOverview({
    /// Today in the flat's time zone; `state` is relative to it.
    required Date today,

    /// In the order they were created.
    required List<CleaningPlan> plans,

    /// Tally lists (Strichliste), in the order they were created.
    required List<Tally> tallies,

    /// Everyone who was ever in the flat, for names of past doers.
    required List<Person> people,
  }) = _CleaningOverview;

  factory CleaningOverview.fromJson(Map<String, Object?> json) =>
      _$CleaningOverviewFromJson(json);
}
