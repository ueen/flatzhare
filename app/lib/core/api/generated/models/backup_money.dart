// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'backup_expense.dart';
import 'backup_fixed_cost.dart';
import 'backup_fixed_split.dart';
import 'backup_settlement.dart';

part 'backup_money.freezed.dart';
part 'backup_money.g.dart';

@Freezed()
abstract class BackupMoney with _$BackupMoney {
  const factory BackupMoney({
    List<BackupExpense>? expenses,
    List<BackupSettlement>? settlements,
    @JsonKey(name: 'fixed_costs') List<BackupFixedCost>? fixedCosts,
    @JsonKey(name: 'fixed_split') BackupFixedSplit? fixedSplit,
  }) = _BackupMoney;

  factory BackupMoney.fromJson(Map<String, Object?> json) =>
      _$BackupMoneyFromJson(json);
}
