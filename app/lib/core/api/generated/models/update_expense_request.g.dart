// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_expense_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateExpenseRequest _$UpdateExpenseRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateExpenseRequest(
  title: json['title'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
  paidBy: json['paid_by'] as String,
  splitBetween: (json['split_between'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  spentOn: json['spent_on'] as String,
  shares: (json['shares'] as List<dynamic>?)
      ?.map((e) => ExpenseShare.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$UpdateExpenseRequestToJson(
  _UpdateExpenseRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'amount_cents': instance.amountCents,
  'paid_by': instance.paidBy,
  'split_between': instance.splitBetween,
  'spent_on': instance.spentOn,
  'shares': instance.shares?.map((e) => e.toJson()).toList(),
};
