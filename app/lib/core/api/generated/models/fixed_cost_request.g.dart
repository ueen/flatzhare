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
      bufferCents: (json['buffer_cents'] as num?)?.toInt() ?? 0,
      splitBetween: (json['split_between'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      interval: json['interval'] == null
          ? null
          : FixedCostInterval.fromJson(json['interval'] as String),
      startMonth: json['start_month'] as String?,
      parts: (json['parts'] as List<dynamic>?)
          ?.map((e) => FixedCostPart.fromJson(e as Map<String, dynamic>))
          .toList(),
      split: json['split'] == null
          ? null
          : CostSplit.fromJson(json['split'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FixedCostRequestToJson(_FixedCostRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'paid_by': instance.paidBy,
      'active': instance.active,
      'buffer_cents': instance.bufferCents,
      'split_between': instance.splitBetween,
      'interval': instance.interval?.toJson(),
      'start_month': instance.startMonth,
      'parts': instance.parts?.map((e) => e.toJson()).toList(),
      'split': instance.split?.toJson(),
    };
