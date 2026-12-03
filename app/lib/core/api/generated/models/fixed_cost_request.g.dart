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
      splitEqually: json['split_equally'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      interval: json['interval'] == null
          ? null
          : FixedCostInterval.fromJson(json['interval'] as String),
    );

Map<String, dynamic> _$FixedCostRequestToJson(_FixedCostRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'paid_by': instance.paidBy,
      'split_equally': instance.splitEqually,
      'active': instance.active,
      'interval': instance.interval?.toJson(),
    };
