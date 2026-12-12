// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_expense_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateExpenseRequest _$CreateExpenseRequestFromJson(
  Map<String, dynamic> json,
) => _CreateExpenseRequest(
  title: json['title'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
  paidBy: json['paid_by'] as String,
  splitBetween: (json['split_between'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  shares: (json['shares'] as List<dynamic>?)
      ?.map((e) => ExpenseShare.fromJson(e as Map<String, dynamic>))
      .toList(),
  spentOn: json['spent_on'] as String?,
);

Map<String, dynamic> _$CreateExpenseRequestToJson(
  _CreateExpenseRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'amount_cents': instance.amountCents,
  'paid_by': instance.paidBy,
  'split_between': instance.splitBetween,
  'shares': instance.shares?.map((e) => e.toJson()).toList(),
  'spent_on': instance.spentOn,
};
