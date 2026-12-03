// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cost_split_member.dart';
import 'cost_split_mode.dart';

part 'cost_split.freezed.dart';
part 'cost_split.g.dart';

@Freezed()
abstract class CostSplit with _$CostSplit {
  const factory CostSplit({
    required CostSplitMode mode,

    /// Who shares, with the number their mode needs. Empty for equal.
    required List<CostSplitMember> members,

    /// Area mode only. The part split equally between everyone listed.
    @JsonKey(name: 'equal_share_pct') @Default(50) int equalSharePct,
  }) = _CostSplit;

  factory CostSplit.fromJson(Map<String, Object?> json) =>
      _$CostSplitFromJson(json);
}
