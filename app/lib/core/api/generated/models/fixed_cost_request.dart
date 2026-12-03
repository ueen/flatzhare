// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cost_split.dart';
import 'fixed_cost_interval.dart';
import 'fixed_cost_part.dart';

part 'fixed_cost_request.freezed.dart';
part 'fixed_cost_request.g.dart';

@Freezed()
abstract class FixedCostRequest with _$FixedCostRequest {
  const factory FixedCostRequest({
    required String title,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'paid_by') required String paidBy,
    @Default(true) bool active,

    /// Added to every share each period, e.g. towards a utilities top-up later.
    @JsonKey(name: 'buffer_cents') @Default(0) int bufferCents,

    /// Member ids; null or missing = everyone. Ignored unless the split mode is equal.
    @JsonKey(name: 'split_between') List<String>? splitBetween,
    FixedCostInterval? interval,

    /// Default the current month.
    @JsonKey(name: 'start_month') String? startMonth,

    /// Optional breakdown. When given, amount_cents must be the sum of the parts.
    List<FixedCostPart>? parts,

    /// Missing = equal.
    CostSplit? split,
  }) = _FixedCostRequest;

  factory FixedCostRequest.fromJson(Map<String, Object?> json) =>
      _$FixedCostRequestFromJson(json);
}
