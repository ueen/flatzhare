// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MoneyEvent _$MoneyEventFromJson(Map<String, dynamic> json) => _MoneyEvent(
  id: json['id'] as String,
  at: DateTime.parse(json['at'] as String),
  by: json['by'] as String?,
  action: MoneyAction.fromJson(json['action'] as String),
  title: json['title'] as String?,
  amountCents: (json['amount_cents'] as num?)?.toInt(),
  previousAmountCents: (json['previous_amount_cents'] as num?)?.toInt(),
  fromId: json['from_id'] as String?,
  toId: json['to_id'] as String?,
);

Map<String, dynamic> _$MoneyEventToJson(_MoneyEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'at': instance.at.toIso8601String(),
      'by': instance.by,
      'action': instance.action.toJson(),
      'title': instance.title,
      'amount_cents': instance.amountCents,
      'previous_amount_cents': instance.previousAmountCents,
      'from_id': instance.fromId,
      'to_id': instance.toId,
    };
