// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cents.dart';
import 'date.dart';
import 'expense_share.dart';

part 'expense.freezed.dart';
part 'expense.g.dart';

@Freezed()
abstract class Expense with _$Expense {
  const factory Expense({
    required String id,
    required String title,
    @JsonKey(name: 'amount_cents') required Cents amountCents,

    /// The member who paid (may have left the flat since; see `people`).
    @JsonKey(name: 'paid_by') required String paidBy,

    /// Who carries how much; adds up to `amount_cents`.
    required List<ExpenseShare> shares,
    @JsonKey(name: 'spent_on') required Date spentOn,

    /// Set when the server booked this for a fixed cost.
    @JsonKey(name: 'fixed_cost_id') required String? fixedCostId,

    /// For fixed costs, the month the period starts (`YYYY-MM`).
    required String? period,

    /// Null when the server booked it for a fixed cost.
    @JsonKey(name: 'created_by') required String? createdBy,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _Expense;

  factory Expense.fromJson(Map<String, Object?> json) =>
      _$ExpenseFromJson(json);
}
