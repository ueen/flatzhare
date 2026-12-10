// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupExpense _$BackupExpenseFromJson(Map<String, dynamic> json) =>
    _BackupExpense(
      title: json['title'] as String,
      amountCents: (json['amount_cents'] as num).toInt(),
      paidBy: json['paid_by'] as String,
      spentOn: json['spent_on'] as String,
      shares: (json['shares'] as List<dynamic>)
          .map((e) => ExpenseShare.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$BackupExpenseToJson(_BackupExpense instance) =>
    <String, dynamic>{
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'paid_by': instance.paidBy,
      'spent_on': instance.spentOn,
      'shares': instance.shares.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt?.toIso8601String(),
    };
