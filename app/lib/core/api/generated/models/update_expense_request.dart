// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'expense_share.dart';

part 'update_expense_request.freezed.dart';
part 'update_expense_request.g.dart';

@Freezed()
abstract class UpdateExpenseRequest with _$UpdateExpenseRequest {
  const factory UpdateExpenseRequest({
    required String title,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'paid_by') required String paidBy,
    @JsonKey(name: 'split_between') required List<String> splitBetween,
    @JsonKey(name: 'spent_on') required Date spentOn,

    /// Shares set by hand, instead of an equal split: distinct members, each 0 to `amount_cents`, adding up to `amount_cents`. A zero share leaves that person out. When given, `split_between` is ignored.
    List<ExpenseShare>? shares,
  }) = _UpdateExpenseRequest;

  factory UpdateExpenseRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateExpenseRequestFromJson(json);
}
