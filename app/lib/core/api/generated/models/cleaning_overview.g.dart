// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleaning_overview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleaningOverview _$CleaningOverviewFromJson(Map<String, dynamic> json) =>
    _CleaningOverview(
      today: json['today'] as String,
      plans: (json['plans'] as List<dynamic>)
          .map((e) => CleaningPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      tallies: (json['tallies'] as List<dynamic>)
          .map((e) => Tally.fromJson(e as Map<String, dynamic>))
          .toList(),
      people: (json['people'] as List<dynamic>)
          .map((e) => Person.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CleaningOverviewToJson(_CleaningOverview instance) =>
    <String, dynamic>{
      'today': instance.today,
      'plans': instance.plans.map((e) => e.toJson()).toList(),
      'tallies': instance.tallies.map((e) => e.toJson()).toList(),
      'people': instance.people.map((e) => e.toJson()).toList(),
    };
