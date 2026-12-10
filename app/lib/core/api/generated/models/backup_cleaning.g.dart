// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_cleaning.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupCleaning _$BackupCleaningFromJson(Map<String, dynamic> json) =>
    _BackupCleaning(
      plans: (json['plans'] as List<dynamic>?)
          ?.map((e) => BackupCleaningPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      tallies: (json['tallies'] as List<dynamic>?)
          ?.map((e) => BackupTally.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$BackupCleaningToJson(_BackupCleaning instance) =>
    <String, dynamic>{
      'plans': instance.plans?.map((e) => e.toJson()).toList(),
      'tallies': instance.tallies?.map((e) => e.toJson()).toList(),
    };
