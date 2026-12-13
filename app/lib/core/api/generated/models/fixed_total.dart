// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'pay_to.dart';

part 'fixed_total.freezed.dart';
part 'fixed_total.g.dart';

/// One person's fixed costs per month, and whom to pay.
@Freezed()
abstract class FixedTotal with _$FixedTotal {
  const factory FixedTotal({
    @JsonKey(name: 'member_id') required String memberId,

    /// Their shares of all active fixed costs plus the buffer.
    @JsonKey(name: 'total_cents') required int totalCents,
    @JsonKey(name: 'buffer_cents') required int bufferCents,

    /// Whom to pay how much each month so that those who pay the providers get the others' shares back, in as few payments as possible across the flat (a member never pays someone who also pays them). Costs without a payer need no payments. Without themselves.
    @JsonKey(name: 'pay_to') required List<PayTo> payTo,
  }) = _FixedTotal;

  factory FixedTotal.fromJson(Map<String, Object?> json) =>
      _$FixedTotalFromJson(json);
}
