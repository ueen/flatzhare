import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';

DateTime _utc(String ymd) => DateTime.parse('${ymd}T00:00:00Z');

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// Whole days from [from] to [to], both `YYYY-MM-DD` (negative when before).
int daysBetween(String from, String to) =>
    _utc(to).difference(_utc(from)).inDays;

String addDays(String ymd, int days) =>
    DateFormat('yyyy-MM-dd').format(_utc(ymd).add(Duration(days: days)));

/// `Mon` … `Sun` for ISO weekday 1 … 7.
String weekdayShort(BuildContext context, int isoDay) =>
    DateFormat.E(_locale(context)).format(DateTime.utc(2024, 1, isoDay));

/// `Thursday` within the next week, `14 Dec` further out.
String dateShort(BuildContext context, String today, String ymd) {
  final d = daysBetween(today, ymd);
  final date = _utc(ymd);
  if (d > 1 && d < 7) return DateFormat.EEEE(_locale(context)).format(date);
  return DateFormat.MMMd(_locale(context)).format(date);
}

/// When the task is due, relative to [today]: "today", "overdue by 2 days" …
String dueText(BuildContext context, String today, String dueOn) {
  final l = AppLocalizations.of(context);
  final d = daysBetween(today, dueOn);
  if (d < 0) return l.cleaningOverdueBy(-d);
  if (d == 0) return l.cleaningDueToday;
  if (d == 1) return l.cleaningDueTomorrow;
  return l.cleaningDueOn(dateShort(context, today, dueOn));
}

/// "today", "yesterday", "Thursday", "2 Dec" for a day in the past.
String pastDayText(BuildContext context, String today, String ymd) {
  final l = AppLocalizations.of(context);
  final d = daysBetween(ymd, today);
  if (d <= 0) return l.dayToday;
  if (d == 1) return l.dayYesterday;
  final date = _utc(ymd);
  if (d < 7) return DateFormat.EEEE(_locale(context)).format(date);
  return DateFormat.MMMd(_locale(context)).format(date);
}

/// "Every 7 days" or "Every 2 weeks on Mon, Thu".
String scheduleText(
  BuildContext context, {
  required TaskSchedule schedule,
  int? intervalDays,
  List<int> weekdays = const [],
  int? everyWeeks,
}) {
  final l = AppLocalizations.of(context);
  if (schedule == TaskSchedule.weekdays) {
    final days = [
      for (final d in weekdays) weekdayShort(context, d),
    ].join(', ');
    return l.cleaningScheduleWeekdays(everyWeeks ?? 1, days);
  }
  return l.cleaningScheduleInterval(intervalDays ?? 7);
}

String effortText(AppLocalizations l, int weight) => switch (weight) {
  1 => l.cleaningEffort1,
  2 => l.cleaningEffort2,
  3 => l.cleaningEffort3,
  4 => l.cleaningEffort4,
  _ => l.cleaningEffort5,
};

String modeText(AppLocalizations l, CleaningMode mode) =>
    mode == CleaningMode.pool ? l.cleaningModePool : l.cleaningModeRotation;

/// Names of current and former members (the overview's `people`).
class CleaningNames {
  CleaningNames(this.l, this.meId, List<Person> people)
    : _people = {for (final p in people) p.id: p};

  final AppLocalizations l;
  final String meId;
  final Map<String, Person> _people;

  String of(String? id) => _people[id]?.name ?? l.moneyFormerMember;

  /// "You" for me, else the name.
  String short(String? id) => id == meId ? l.cleaningYou : of(id);

  /// The name with "(you)" added for me.
  String labelled(String id) =>
      id == meId ? '${of(id)} (${l.memberYou})' : of(id);
}
