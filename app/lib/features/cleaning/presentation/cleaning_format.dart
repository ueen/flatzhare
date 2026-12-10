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

/// `Monday` … `Sunday` for ISO weekday 1 … 7.
String weekdayLong(BuildContext context, int isoDay) =>
    DateFormat.EEEE(_locale(context)).format(DateTime.utc(2024, 1, isoDay));

/// "Every 7 days", "Every Monday", "Every 2 weeks on Monday" or
/// "Every 3 days from Monday".
String scheduleText(BuildContext context, {int? weekday, int? intervalDays}) {
  final l = AppLocalizations.of(context);
  if (weekday == null) return l.cleaningScheduleInterval(intervalDays ?? 7);
  final day = weekdayLong(context, weekday);
  final n = intervalDays ?? 7;
  if (n % 7 == 0) return l.cleaningScheduleWeeksOn(n ~/ 7, day);
  return l.cleaningScheduleDaysFrom(n, day);
}

String modeText(AppLocalizations l, CleaningMode mode) =>
    mode == CleaningMode.pool ? l.cleaningModePool : l.cleaningModeRotation;

/// Names of current and former members (the overview's `people`).
class CleaningNames {
  CleaningNames(this.l, this.meId, List<Person> people)
    : _people = {for (final p in people) p.id: p};

  final AppLocalizations l;
  final String meId;
  final Map<String, Person> _people;

  /// Everyone's ids in the order of `people` (the order they joined).
  List<String> get ids => _people.keys.toList();

  /// The current members' ids, in join order (for their colours).
  List<String> get currentIds => [
    for (final p in _people.values)
      if (!p.removed) p.id,
  ];

  String of(String? id) => _people[id]?.name ?? l.moneyFormerMember;

  /// The name. Everyone is shown by name, "you" included: it reads the same
  /// for everyone and fits every grammar.
  String short(String? id) => of(id);

  /// Same as [short]; kept for the places that used to add "(you)".
  String labelled(String id) => of(id);
}

/// The symbol for a small task (counts a third), as on its switch.
const smallTaskIcon = Icons.compress;

/// A task's name with its small-task symbol and any [badges] right after it.
class TaskTitle extends StatelessWidget {
  const TaskTitle(
    this.text, {
    super.key,
    this.small = false,
    this.badges = const [],
    this.style,
  });

  final String text;
  final bool small;
  final List<Widget> badges;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (!small && badges.isEmpty) return Text(text, style: style);
    return Row(
      spacing: 6,
      children: [
        Flexible(child: Text(text, style: style)),
        if (small)
          Tooltip(
            message: l.cleaningSmallTask,
            child: Icon(
              smallTaskIcon,
              key: const ValueKey('small-badge'),
              size: 16,
              color: theme.colorScheme.outline,
              semanticLabel: l.cleaningSmallTask,
            ),
          ),
        ...badges,
      ],
    );
  }
}
