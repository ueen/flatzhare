// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_overview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MoneyOverview _$MoneyOverviewFromJson(Map<String, dynamic> json) =>
    _MoneyOverview(
      people: (json['people'] as List<dynamic>)
          .map((e) => Person.fromJson(e as Map<String, dynamic>))
          .toList(),
      balances: (json['balances'] as List<dynamic>)
          .map((e) => Balance.fromJson(e as Map<String, dynamic>))
          .toList(),
      transfers: (json['transfers'] as List<dynamic>)
          .map((e) => Transfer.fromJson(e as Map<String, dynamic>))
          .toList(),
      expenses: (json['expenses'] as List<dynamic>)
          .map((e) => Expense.fromJson(e as Map<String, dynamic>))
          .toList(),
      fixedCosts: (json['fixed_costs'] as List<dynamic>)
          .map((e) => FixedCost.fromJson(e as Map<String, dynamic>))
          .toList(),
      fixedSplit: FixedSplit.fromJson(
        json['fixed_split'] as Map<String, dynamic>,
      ),
      fixedTotals: (json['fixed_totals'] as List<dynamic>)
          .map((e) => FixedTotal.fromJson(e as Map<String, dynamic>))
          .toList(),
      settlements: (json['settlements'] as List<dynamic>)
          .map((e) => Settlement.fromJson(e as Map<String, dynamic>))
          .toList(),
      activity: (json['activity'] as List<dynamic>)
          .map((e) => MoneyEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MoneyOverviewToJson(_MoneyOverview instance) =>
    <String, dynamic>{
      'people': instance.people.map((e) => e.toJson()).toList(),
      'balances': instance.balances.map((e) => e.toJson()).toList(),
      'transfers': instance.transfers.map((e) => e.toJson()).toList(),
      'expenses': instance.expenses.map((e) => e.toJson()).toList(),
      'fixed_costs': instance.fixedCosts.map((e) => e.toJson()).toList(),
      'fixed_split': instance.fixedSplit.toJson(),
      'fixed_totals': instance.fixedTotals.map((e) => e.toJson()).toList(),
      'settlements': instance.settlements.map((e) => e.toJson()).toList(),
      'activity': instance.activity.map((e) => e.toJson()).toList(),
    };
