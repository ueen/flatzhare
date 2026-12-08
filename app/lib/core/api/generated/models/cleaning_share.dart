// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cleaning_share.freezed.dart';
part 'cleaning_share.g.dart';

@Freezed()
abstract class CleaningShare with _$CleaningShare {
  const factory CleaningShare({
    @JsonKey(name: 'member_id') required String memberId,

    /// Tasks done.
    required int done,

    /// Effort done (a task is 3, a small task 1).
    required int effort,

    /// The effort that would be their equal share of the days they were home.
    @JsonKey(name: 'fair_effort') required num fairEffort,
  }) = _CleaningShare;

  factory CleaningShare.fromJson(Map<String, Object?> json) =>
      _$CleaningShareFromJson(json);
}
