// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'tally_count.freezed.dart';
part 'tally_count.g.dart';

@Freezed()
abstract class TallyCount with _$TallyCount {
  const factory TallyCount({
    @JsonKey(name: 'member_id') required String memberId,
    required int count,
  }) = _TallyCount;

  factory TallyCount.fromJson(Map<String, Object?> json) =>
      _$TallyCountFromJson(json);
}
