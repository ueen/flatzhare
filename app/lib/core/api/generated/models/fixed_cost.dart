// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cents.dart';
import 'expense_share.dart';
import 'fixed_cost_interval.dart';

part 'fixed_cost.freezed.dart';
part 'fixed_cost.g.dart';

@Freezed()
abstract class FixedCost with _$FixedCost {
  const factory FixedCost({
    required String id,
    required String title,
    @JsonKey(name: 'amount_cents') required Cents amountCents,
    required FixedCostInterval interval,

    /// amount_cents per month (quarterly ÷ 3, yearly ÷ 12, rounded to cents).
    @JsonKey(name: 'monthly_cents') required int monthlyCents,

    /// The member who pays the landlord / provider. Null: nobody in particular, e.g. it's paid from a shared flat account, so nobody pays anybody for it. (Apps before 0.9.0 get an empty string instead.)
    @JsonKey(name: 'paid_by') required String? paidBy,

    /// Shared equally by everyone in the flat instead of by the flat's split (e.g. utilities).
    @JsonKey(name: 'split_equally') required bool splitEqually,

    /// Paused fixed costs count for nobody.
    required bool active,

    /// What each current member pays of it per month. Empty when paused.
    required List<ExpenseShare> shares,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _FixedCost;

  factory FixedCost.fromJson(Map<String, Object?> json) =>
      _$FixedCostFromJson(json);
}
