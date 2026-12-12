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

/// The units an interval can be typed in. A month counts as 30 days.
enum IntervalUnit {
  days(1),
  weeks(7),
  months(30);

  const IntervalUnit(this.size);

  /// Days in one unit.
  final int size;

  /// The next unit, for the tap on the unit: days, weeks, months, days …
  IntervalUnit get next => values[(index + 1) % values.length];

  /// The unit [intervalDays] reads best in: months for multiples of 30,
  /// weeks for multiples of 7, else days.
  static IntervalUnit of(int intervalDays) => intervalDays % 30 == 0
      ? months
      : intervalDays % 7 == 0
      ? weeks
      : days;

  /// "days", "weeks", "months" after a typed count.
  String label(AppLocalizations l) => switch (this) {
    days => l.cleaningIntervalSuffix,
    weeks => l.cleaningIntervalWeeks,
    months => l.cleaningIntervalMonths,
  };
}

/// "Every 3 days", "Every 2 weeks", "Every month".
String everyText(AppLocalizations l, int intervalDays) {
  final unit = IntervalUnit.of(intervalDays);
  final n = intervalDays ~/ unit.size;
  return switch (unit) {
    IntervalUnit.days => l.cleaningScheduleInterval(n),
    IntervalUnit.weeks => l.cleaningEveryWeeks(n),
    IntervalUnit.months => l.cleaningEveryMonths(n),
  };
}

/// "3 days", "2 weeks", "1 month".
String spanText(AppLocalizations l, int intervalDays) {
  final unit = IntervalUnit.of(intervalDays);
  final n = intervalDays ~/ unit.size;
  return switch (unit) {
    IntervalUnit.days => l.cleaningSpanDays(n),
    IntervalUnit.weeks => l.cleaningSpanWeeks(n),
    IntervalUnit.months => l.cleaningSpanMonths(n),
  };
}

/// "Every 7 days", "Every Monday", "Every week on Monday", "Every 2 weeks on
/// Monday" or "Every 3 days, starting on a Monday": with both set, both show.
String scheduleText(BuildContext context, {int? weekday, int? intervalDays}) {
  final l = AppLocalizations.of(context);
  if (weekday == null) return everyText(l, intervalDays ?? 7);
  final day = weekdayLong(context, weekday);
  if (intervalDays == null) return l.cleaningScheduleWeekday(day);
  final every = everyText(l, intervalDays);
  // A whole number of weeks stays on that weekday; anything else moves on.
  return intervalDays % 7 == 0
      ? l.cleaningScheduleEveryOn(every, day)
      : l.cleaningScheduleEveryFrom(every, day);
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

/// A plan's tasks in the order to show them: the soonest due first, then
/// mine, then the others' grouped by name, then the plan's own order.
///
/// A task done today sorts as due today and by who did it, not by its next
/// date and new assignee: ticking it leaves it where it was until tomorrow.
List<CleaningTask> sortedTasks(
  List<CleaningTask> tasks, {
  required String today,
  required CleaningNames names,
}) {
  bool doneToday(CleaningTask t) => t.lastDoneOn == today;
  String due(CleaningTask t) => doneToday(t) ? today : t.dueOn;
  String? owner(CleaningTask t) => doneToday(t) ? t.lastDoneBy : t.assigneeId;
  int who(CleaningTask t) => switch (owner(t)) {
    final id? when id == names.meId => 0,
    null => 2,
    _ => 1,
  };
  final order = {for (final (i, t) in tasks.indexed) t.id: i};
  return [...tasks]..sort((a, b) {
    var c = due(a).compareTo(due(b));
    if (c != 0) return c;
    c = who(a).compareTo(who(b));
    if (c != 0) return c;
    if (who(a) == 1) {
      final (x, y) = (owner(a)!, owner(b)!);
      c = names.of(x).toLowerCase().compareTo(names.of(y).toLowerCase());
      if (c != 0) return c;
      c = x.compareTo(y);
      if (c != 0) return c;
    }
    return order[a.id]!.compareTo(order[b.id]!);
  });
}
