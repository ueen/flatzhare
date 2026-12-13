// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_cost.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedCost _$FixedCostFromJson(Map<String, dynamic> json) => _FixedCost(
  id: json['id'] as String,
  title: json['title'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
  interval: FixedCostInterval.fromJson(json['interval'] as String),
  monthlyCents: (json['monthly_cents'] as num).toInt(),
  paidBy: json['paid_by'] as String?,
  splitEqually: json['split_equally'] as bool,
  active: json['active'] as bool,
  shares: (json['shares'] as List<dynamic>)
      .map((e) => ExpenseShare.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$FixedCostToJson(_FixedCost instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'interval': instance.interval.toJson(),
      'monthly_cents': instance.monthlyCents,
      'paid_by': instance.paidBy,
      'split_equally': instance.splitEqually,
      'active': instance.active,
      'shares': instance.shares.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'version': instance.version,
    };
