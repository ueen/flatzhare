// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'fixed_cost_interval.dart';

part 'backup_fixed_cost.freezed.dart';
part 'backup_fixed_cost.g.dart';

@Freezed()
abstract class BackupFixedCost with _$BackupFixedCost {
  const factory BackupFixedCost({
    required String title,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'split_equally') @Default(false) bool splitEqually,
    @Default(true) bool active,
    FixedCostInterval? interval,

    /// Null for nobody in particular (a flat account).
    @JsonKey(name: 'paid_by') String? paidBy,
    @JsonKey(name: 'start_month') String? startMonth,
  }) = _BackupFixedCost;

  factory BackupFixedCost.fromJson(Map<String, Object?> json) =>
      _$BackupFixedCostFromJson(json);
}
