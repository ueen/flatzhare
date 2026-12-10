// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'expense_share.dart';

part 'backup_expense.freezed.dart';
part 'backup_expense.g.dart';

@Freezed()
abstract class BackupExpense with _$BackupExpense {
  const factory BackupExpense({
    required String title,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'paid_by') required String paidBy,
    @JsonKey(name: 'spent_on') required Date spentOn,

    /// Must add up to amount_cents.
    required List<ExpenseShare> shares,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _BackupExpense;

  factory BackupExpense.fromJson(Map<String, Object?> json) =>
      _$BackupExpenseFromJson(json);
}
