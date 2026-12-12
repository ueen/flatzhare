// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'date.dart';
import 'expense_share.dart';

part 'create_expense_request.freezed.dart';
part 'create_expense_request.g.dart';

@Freezed()
abstract class CreateExpenseRequest with _$CreateExpenseRequest {
  const factory CreateExpenseRequest({
    required String title,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'paid_by') required String paidBy,

    /// Member ids. Default: everyone present.
    @JsonKey(name: 'split_between') List<String>? splitBetween,

    /// Shares set by hand, instead of an equal split: distinct members, each 0 to `amount_cents`, adding up to `amount_cents`. A zero share leaves that person out. When given, `split_between` is ignored.
    List<ExpenseShare>? shares,

    /// Default today.
    @JsonKey(name: 'spent_on') Date? spentOn,
  }) = _CreateExpenseRequest;

  factory CreateExpenseRequest.fromJson(Map<String, Object?> json) =>
      _$CreateExpenseRequestFromJson(json);
}
