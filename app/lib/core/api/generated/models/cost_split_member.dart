// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cost_split_member.freezed.dart';
part 'cost_split_member.g.dart';

@Freezed()
abstract class CostSplitMember with _$CostSplitMember {
  const factory CostSplitMember({
    @JsonKey(name: 'member_id') required String memberId,

    /// Area mode. Weighs a room up or down (balcony, light, own bathroom). Two decimals.
    @Default(1) num factor,

    /// Area mode. One decimal.
    @JsonKey(name: 'room_m2') num? roomM2,

    /// Percent mode. Two decimals.
    num? percent,

    /// Income mode. Visible to everyone in the flat.
    @JsonKey(name: 'net_income_cents') int? netIncomeCents,
  }) = _CostSplitMember;

  factory CostSplitMember.fromJson(Map<String, Object?> json) =>
      _$CostSplitMemberFromJson(json);
}
