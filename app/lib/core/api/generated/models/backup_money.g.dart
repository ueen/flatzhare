// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_money.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupMoney _$BackupMoneyFromJson(Map<String, dynamic> json) => _BackupMoney(
  expenses: (json['expenses'] as List<dynamic>?)
      ?.map((e) => BackupExpense.fromJson(e as Map<String, dynamic>))
      .toList(),
  settlements: (json['settlements'] as List<dynamic>?)
      ?.map((e) => BackupSettlement.fromJson(e as Map<String, dynamic>))
      .toList(),
  fixedCosts: (json['fixed_costs'] as List<dynamic>?)
      ?.map((e) => BackupFixedCost.fromJson(e as Map<String, dynamic>))
      .toList(),
  fixedSplit: json['fixed_split'] == null
      ? null
      : BackupFixedSplit.fromJson(json['fixed_split'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BackupMoneyToJson(_BackupMoney instance) =>
    <String, dynamic>{
      'expenses': instance.expenses?.map((e) => e.toJson()).toList(),
      'settlements': instance.settlements?.map((e) => e.toJson()).toList(),
      'fixed_costs': instance.fixedCosts?.map((e) => e.toJson()).toList(),
      'fixed_split': instance.fixedSplit?.toJson(),
    };
