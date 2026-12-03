// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum MoneyAction {
  @JsonValue('expense_created')
  expenseCreated('expense_created'),
  @JsonValue('expense_updated')
  expenseUpdated('expense_updated'),
  @JsonValue('expense_deleted')
  expenseDeleted('expense_deleted'),
  @JsonValue('expense_booked')
  expenseBooked('expense_booked'),
  @JsonValue('fixed_cost_created')
  fixedCostCreated('fixed_cost_created'),
  @JsonValue('fixed_cost_updated')
  fixedCostUpdated('fixed_cost_updated'),
  @JsonValue('fixed_cost_deleted')
  fixedCostDeleted('fixed_cost_deleted'),
  @JsonValue('fixed_split_updated')
  fixedSplitUpdated('fixed_split_updated'),
  @JsonValue('settlement_created')
  settlementCreated('settlement_created'),
  @JsonValue('settlement_deleted')
  settlementDeleted('settlement_deleted'),

  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const MoneyAction(this.json);

  factory MoneyAction.fromJson(String json) =>
      values.firstWhere((e) => e.json == json, orElse: () => $unknown);

  final String? json;
  String toJson() {
    final value = json;
    if (value == null) {
      throw StateError(
        'Cannot convert enum value with null JSON representation to String. '
        'This usually happens for \$unknown or @JsonValue(null) entries.',
      );
    }
    return value as String;
  }

  @override
  String toString() => json?.toString() ?? super.toString();

  /// Returns all defined enum values excluding the $unknown value.
  static List<MoneyAction> get $valuesDefined =>
      values.where((value) => value != $unknown).toList();
}
