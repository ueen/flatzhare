// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_share.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpenseShare _$ExpenseShareFromJson(Map<String, dynamic> json) =>
    _ExpenseShare(
      memberId: json['member_id'] as String,
      shareCents: (json['share_cents'] as num).toInt(),
    );

Map<String, dynamic> _$ExpenseShareToJson(_ExpenseShare instance) =>
    <String, dynamic>{
      'member_id': instance.memberId,
      'share_cents': instance.shareCents,
    };
