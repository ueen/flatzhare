// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_cost_part.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedCostPart _$FixedCostPartFromJson(Map<String, dynamic> json) =>
    _FixedCostPart(
      label: json['label'] as String,
      amountCents: (json['amount_cents'] as num).toInt(),
    );

Map<String, dynamic> _$FixedCostPartToJson(_FixedCostPart instance) =>
    <String, dynamic>{
      'label': instance.label,
      'amount_cents': instance.amountCents,
    };
