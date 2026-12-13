import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/cents.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// `12.34` / `12,34`: amounts have no currency, just two decimals.
String amountText(BuildContext context, int cents) =>
    formatCents(cents, _locale(context));

/// `33.33` / `33,33` for basis points (10000 = 100 %): up to two decimals,
/// none when they're zero. No % sign.
String percentText(BuildContext context, int basisPoints) =>
    NumberFormat.decimalPatternDigits(
          locale: _locale(context),
          decimalDigits: 2,
        )
        .format(basisPoints / 100)
        .replaceAll(RegExp(r'[^\d.,]'), '')
        .replaceFirst(RegExp(r'[.,]?0+$'), '');

/// `28 Nov 2026` for a `YYYY-MM-DD` date.
String dayText(BuildContext context, String ymd) {
  final date = DateTime.tryParse(ymd);
  if (date == null) return ymd;
  return DateFormat.yMMMd(_locale(context)).format(date);
}

String ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String ym(DateTime d) => DateFormat('yyyy-MM').format(d);

/// Names for money rows, which may mention members who left the flat.
class MoneyNames {
  MoneyNames(this.l, this.meId, List<Person> people)
    : _people = {for (final p in people) p.id: p};

  final AppLocalizations l;
  final String meId;
  final Map<String, Person> _people;

  /// The name, or "Former member" for an id nobody knows any more.
  String of(String? id) => _people[id]?.name ?? l.moneyFormerMember;

  /// The name with "(left)" added for someone who left the flat.
  String labelled(String id) {
    final name = of(id);
    if (_people[id]?.removed ?? false) return '$name (${l.moneyLeftFlat})';
    return name;
  }

  /// The current members' ids, in join order (for their colours).
  List<String> get currentIds => [
    for (final p in _people.values)
      if (!p.removed) p.id,
  ];
}

String intervalText(AppLocalizations l, FixedCostInterval interval) =>
    switch (interval) {
      FixedCostInterval.quarterly => l.intervalQuarterly,
      FixedCostInterval.yearly => l.intervalYearly,
      _ => l.intervalMonthly,
    };
