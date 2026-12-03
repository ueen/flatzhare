// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cents.dart';
import 'cost_split.dart';
import 'expense_share.dart';
import 'fixed_cost_interval.dart';
import 'fixed_cost_part.dart';

part 'fixed_cost.freezed.dart';
part 'fixed_cost.g.dart';

@Freezed()
abstract class FixedCost with _$FixedCost {
  const factory FixedCost({
    required String id,
    required String title,
    @JsonKey(name: 'amount_cents') required Cents amountCents,

    /// The member who pays the landlord / provider.
    @JsonKey(name: 'paid_by') required String paidBy,

    /// Member ids, or null for everyone in the flat (away or not) when the period starts. With a split mode other than equal, the members the split lists.
    @JsonKey(name: 'split_between') required List<String>? splitBetween,
    required FixedCostInterval interval,

    /// The first period (`YYYY-MM`).
    @JsonKey(name: 'start_month') required String startMonth,

    /// Paused fixed costs book nothing.
    required bool active,

    /// The next period that will be booked (`YYYY-MM`).
    @JsonKey(name: 'next_period') required String nextPeriod,

    /// What the amount is made of (display only; the cost is split as a whole).
    required List<FixedCostPart> parts,
    required CostSplit split,

    /// Added to every share each period; the booked expense is amount_cents plus all buffers.
    @JsonKey(name: 'buffer_cents') required int bufferCents,

    /// What each current member would pay for one period (buffer included), as it would be booked now.
    required List<ExpenseShare> shares,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _FixedCost;

  factory FixedCost.fromJson(Map<String, Object?> json) =>
      _$FixedCostFromJson(json);
}
