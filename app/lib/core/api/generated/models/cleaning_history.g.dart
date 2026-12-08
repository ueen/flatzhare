// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningHistory _$CleaningHistoryFromJson(Map<String, dynamic> json) =>
    _CleaningHistory(
      from: json['from'] as String,
      to: json['to'] as String,
      entries: (json['entries'] as List<dynamic>)
          .map((e) => CleaningHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      shares: (json['shares'] as List<dynamic>)
          .map((e) => CleaningShare.fromJson(e as Map<String, dynamic>))
          .toList(),
      people: (json['people'] as List<dynamic>)
          .map((e) => Person.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CleaningHistoryToJson(_CleaningHistory instance) =>
    <String, dynamic>{
      'from': instance.from,
      'to': instance.to,
      'entries': instance.entries.map((e) => e.toJson()).toList(),
      'shares': instance.shares.map((e) => e.toJson()).toList(),
      'people': instance.people.map((e) => e.toJson()).toList(),
    };
