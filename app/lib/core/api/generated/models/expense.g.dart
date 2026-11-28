// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Expense _$ExpenseFromJson(Map<String, dynamic> json) => _Expense(
  id: json['id'] as String,
  title: json['title'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
  paidBy: json['paid_by'] as String,
  shares: (json['shares'] as List<dynamic>)
      .map((e) => ExpenseShare.fromJson(e as Map<String, dynamic>))
      .toList(),
  spentOn: json['spent_on'] as String,
  fixedCostId: json['fixed_cost_id'] as String?,
  period: json['period'] as String?,
  createdBy: json['created_by'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$ExpenseToJson(_Expense instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'amount_cents': instance.amountCents,
  'paid_by': instance.paidBy,
  'shares': instance.shares.map((e) => e.toJson()).toList(),
  'spent_on': instance.spentOn,
  'fixed_cost_id': instance.fixedCostId,
  'period': instance.period,
  'created_by': instance.createdBy,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'version': instance.version,
};
