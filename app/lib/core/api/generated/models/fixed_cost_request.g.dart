// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_cost_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedCostRequest _$FixedCostRequestFromJson(Map<String, dynamic> json) =>
    _FixedCostRequest(
      title: json['title'] as String,
      amountCents: (json['amount_cents'] as num).toInt(),
      paidBy: json['paid_by'] as String,
      active: json['active'] as bool? ?? true,
      splitBetween: (json['split_between'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      interval: json['interval'] == null
          ? null
          : FixedCostInterval.fromJson(json['interval'] as String),
      startMonth: json['start_month'] as String?,
    );

Map<String, dynamic> _$FixedCostRequestToJson(_FixedCostRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'paid_by': instance.paidBy,
      'active': instance.active,
      'split_between': instance.splitBetween,
      'interval': instance.interval?.toJson(),
      'start_month': instance.startMonth,
    };
