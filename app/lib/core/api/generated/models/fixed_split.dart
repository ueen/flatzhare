// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cost_split.dart';

part 'fixed_split.freezed.dart';
part 'fixed_split.g.dart';

@Freezed()
abstract class FixedSplit with _$FixedSplit {
  const factory FixedSplit({
    required CostSplit split,

    /// Per person and month, on top of their fixed costs (only for those who pay something).
    @JsonKey(name: 'buffer_cents') required int bufferCents,
    @JsonKey(name: 'updated_at') required DateTime? updatedAt,

    /// 0 while the flat has never set a split (then it is equal).
    required int version,
  }) = _FixedSplit;

  factory FixedSplit.fromJson(Map<String, Object?> json) =>
      _$FixedSplitFromJson(json);
}
