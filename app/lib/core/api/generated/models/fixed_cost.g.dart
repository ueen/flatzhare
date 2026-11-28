// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_cost.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedCost _$FixedCostFromJson(Map<String, dynamic> json) => _FixedCost(
  id: json['id'] as String,
  title: json['title'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
  paidBy: json['paid_by'] as String,
  splitBetween: (json['split_between'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  interval: FixedCostInterval.fromJson(json['interval'] as String),
  startMonth: json['start_month'] as String,
  active: json['active'] as bool,
  nextPeriod: json['next_period'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$FixedCostToJson(_FixedCost instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'paid_by': instance.paidBy,
      'split_between': instance.splitBetween,
      'interval': instance.interval.toJson(),
      'start_month': instance.startMonth,
      'active': instance.active,
      'next_period': instance.nextPeriod,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'version': instance.version,
    };
