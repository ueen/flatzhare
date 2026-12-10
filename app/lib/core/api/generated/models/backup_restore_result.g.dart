// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_restore_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupRestoreResult _$BackupRestoreResultFromJson(Map<String, dynamic> json) =>
    _BackupRestoreResult(
      membersAdded: (json['members_added'] as num).toInt(),
      todos: (json['todos'] as num).toInt(),
      cleaningPlans: (json['cleaning_plans'] as num).toInt(),
      tallies: (json['tallies'] as num).toInt(),
      expenses: (json['expenses'] as num).toInt(),
      settlements: (json['settlements'] as num).toInt(),
      fixedCosts: (json['fixed_costs'] as num).toInt(),
    );

Map<String, dynamic> _$BackupRestoreResultToJson(
  _BackupRestoreResult instance,
) => <String, dynamic>{
  'members_added': instance.membersAdded,
  'todos': instance.todos,
  'cleaning_plans': instance.cleaningPlans,
  'tallies': instance.tallies,
  'expenses': instance.expenses,
  'settlements': instance.settlements,
  'fixed_costs': instance.fixedCosts,
};
