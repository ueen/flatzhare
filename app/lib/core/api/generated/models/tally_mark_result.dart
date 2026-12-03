// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'tally.dart';

part 'tally_mark_result.freezed.dart';
part 'tally_mark_result.g.dart';

@Freezed()
abstract class TallyMarkResult with _$TallyMarkResult {
  const factory TallyMarkResult({
    @JsonKey(name: 'mark_id') required String markId,
    required Tally tally,
  }) = _TallyMarkResult;

  factory TallyMarkResult.fromJson(Map<String, Object?> json) =>
      _$TallyMarkResultFromJson(json);
}
