// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_fixed_cost.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupFixedCost _$BackupFixedCostFromJson(Map<String, dynamic> json) =>
    _BackupFixedCost(
      title: json['title'] as String,
      amountCents: (json['amount_cents'] as num).toInt(),
      splitEqually: json['split_equally'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      interval: json['interval'] == null
          ? null
          : FixedCostInterval.fromJson(json['interval'] as String),
      paidBy: json['paid_by'] as String?,
      startMonth: json['start_month'] as String?,
    );

Map<String, dynamic> _$BackupFixedCostToJson(_BackupFixedCost instance) =>
    <String, dynamic>{
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'split_equally': instance.splitEqually,
      'active': instance.active,
      'interval': instance.interval?.toJson(),
      'paid_by': instance.paidBy,
      'start_month': instance.startMonth,
    };
