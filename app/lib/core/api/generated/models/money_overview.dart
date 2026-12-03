// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'balance.dart';
import 'expense.dart';
import 'fixed_cost.dart';
import 'fixed_split.dart';
import 'fixed_total.dart';
import 'money_event.dart';
import 'person.dart';
import 'settlement.dart';
import 'transfer.dart';

part 'money_overview.freezed.dart';
part 'money_overview.g.dart';

@Freezed()
abstract class MoneyOverview with _$MoneyOverview {
  const factory MoneyOverview({
    required List<Person> people,

    /// Everyone in the flat, plus those who left with an open balance.
    required List<Balance> balances,
    required List<Transfer> transfers,

    /// Newest first (spent_on, then created_at).
    required List<Expense> expenses,

    /// Oldest first. Not part of balances.
    @JsonKey(name: 'fixed_costs') required List<FixedCost> fixedCosts,
    @JsonKey(name: 'fixed_split') required FixedSplit fixedSplit,

    /// Per current member, in member order.
    @JsonKey(name: 'fixed_totals') required List<FixedTotal> fixedTotals,

    /// Newest first.
    required List<Settlement> settlements,

    /// The latest 100 money changes, newest first.
    required List<MoneyEvent> activity,
  }) = _MoneyOverview;

  factory MoneyOverview.fromJson(Map<String, Object?> json) =>
      _$MoneyOverviewFromJson(json);
}
