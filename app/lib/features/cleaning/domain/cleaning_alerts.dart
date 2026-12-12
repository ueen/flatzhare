import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';

/// What this device last saw of a task: its latest completions (newest
/// first, a few, so an undo that brings back an older one stays quiet) and
/// who had it then (rotation), to tell "did it for you".
class SeenTask {
  const SeenTask({required this.completions, this.assigneeId});

  factory SeenTask.fromJson(Map<String, Object?> json) => SeenTask(
    completions: [
      for (final c in json['c'] as List<Object?>? ?? const []) c! as String,
    ],
    assigneeId: json['a'] as String?,
  );

  final List<String> completions;
  final String? assigneeId;

  Map<String, Object?> toJson() => {'c': completions, 'a': assigneeId};
}

/// Someone else ticked off a task.
class DoneAlert {
  const DoneAlert({
    required this.taskId,
    required this.taskName,
    required this.doerName,
    required this.completionId,
    required this.forMe,
  });

  final String taskId;
  final String taskName;
  final String doerName;
  final String completionId;

  /// It was my turn (rotation) and they did it.
  final bool forMe;
}

/// How many completions a device remembers per task.
const _keepCompletions = 3;

/// Compares [overview] with what this device saw before. [seen] is null on
/// the first check: then nothing is announced, only remembered. Only
/// completions by others from today or yesterday are announced, so a phone
/// that was off for a week doesn't replay the week.
({List<DoneAlert> alerts, Map<String, SeenTask> seen}) checkCompletions(
  CleaningOverview overview,
  Map<String, SeenTask>? seen,
  String meId,
) {
  final names = {for (final p in overview.people) p.id: p.name};
  final yesterday = addDays(overview.today, -1);
  final alerts = <DoneAlert>[];
  final next = <String, SeenTask>{};
  for (final plan in overview.plans) {
    for (final task in plan.tasks) {
      final before = seen?[task.id];
      final known = before?.completions ?? const <String>[];
      final completion = task.lastCompletionId;
      final isNew = completion != null && !known.contains(completion);
      if (seen != null &&
          isNew &&
          task.lastDoneBy != null &&
          task.lastDoneBy != meId &&
          (task.lastDoneOn ?? '').compareTo(yesterday) >= 0) {
        alerts.add(
          DoneAlert(
            taskId: task.id,
            taskName: task.name,
            doerName: names[task.lastDoneBy] ?? '',
            completionId: completion,
            forMe:
                plan.mode == CleaningMode.rotation &&
                before?.assigneeId == meId,
          ),
        );
      }
      next[task.id] = SeenTask(
        completions: [
          ?completion,
          ...known.where((c) => c != completion),
        ].take(_keepCompletions).toList(),
        assigneeId: task.assigneeId,
      );
    }
  }
  return (alerts: alerts, seen: next);
}

/// One notification for all [alerts]. A single one names the task and
/// says thanks with one of a few lines, picked by the completion so it
/// stays the same when shown twice. Several get one line per doer.
({String title, String body}) doneAlertsText(
  AppLocalizations l,
  List<DoneAlert> alerts,
) {
  if (alerts.length == 1) {
    final alert = alerts.single;
    final name = alert.doerName;
    final lines = [
      l.notifyThanks1(name),
      l.notifyThanks2(name),
      l.notifyThanks3(name),
      l.notifyThanks4(name),
      l.notifyThanks5(name),
      l.notifyThanks6(name),
    ];
    return (
      title: l.notifyDoneTitle(alert.taskName),
      body: alert.forMe
          ? l.notifyDidItForYou(name)
          : lines[stableHash(alert.completionId) % lines.length],
    );
  }
  final byDoer = <String, List<String>>{};
  for (final a in alerts) {
    (byDoer[a.doerName] ??= []).add(a.taskName);
  }
  return (
    title: l.notifyDoneManyTitle,
    body: [
      for (final e in byDoer.entries) l.notifyDoneBy(e.key, e.value.join(', ')),
    ].join('\n'),
  );
}

/// A morning reminder: my tasks due that day, my overdue ones, the pool
/// tasks anyone can do, and what comes up the next day.
class Reminder {
  const Reminder({
    required this.day,
    required this.due,
    required this.overdue,
    required this.pool,
    this.tomorrow = const [],
  });

  /// `YYYY-MM-DD`.
  final String day;
  final List<String> due;
  final List<String> overdue;
  final List<String> pool;

  /// Mine and the pool's, due the day after [day].
  final List<String> tomorrow;

  /// Something is due on [day] itself (not only the next day).
  bool get isDue => due.isNotEmpty || overdue.isNotEmpty || pool.isNotEmpty;
}

/// One reminder per day from [overview]'s today for [days] days, for days
/// with something to do (that day or the next) and while [me] is home.
/// Tasks that stay undone show again as overdue every morning, until a sync
/// says they're done (the app plans again after every check).
List<Reminder> planReminders(
  CleaningOverview overview,
  Member? me, {
  int days = 7,
}) {
  if (me == null) return const [];
  final reminders = <Reminder>[];
  for (var i = 0; i < days; i++) {
    final day = addDays(overview.today, i);
    if (isAwayOn(me, day, overview.today)) continue;
    final next = addDays(day, 1);
    final homeTomorrow = !isAwayOn(me, next, overview.today);
    final due = <String>[];
    final overdue = <String>[];
    final pool = <String>[];
    final tomorrow = <String>[];
    for (final plan in overview.plans) {
      for (final task in plan.tasks) {
        final mine = plan.mode == CleaningMode.pool || task.assigneeId == me.id;
        if (mine && homeTomorrow && task.dueOn == next) {
          tomorrow.add(task.name);
        }
        // Ticked today: nothing more today, and due_on is its next date.
        if (task.state == TaskState.done && day == overview.today) continue;
        final order = task.dueOn.compareTo(day);
        if (order > 0) continue;
        if (plan.mode == CleaningMode.pool) {
          pool.add(task.name);
        } else if (task.assigneeId == me.id) {
          (order == 0 ? due : overdue).add(task.name);
        }
      }
    }
    final reminder = Reminder(
      day: day,
      due: due,
      overdue: overdue,
      pool: pool,
      tomorrow: tomorrow,
    );
    if (reminder.isDue || tomorrow.isNotEmpty) reminders.add(reminder);
  }
  return reminders;
}

/// The reminder as a title and one line per kind.
({String title, String body}) reminderText(AppLocalizations l, Reminder r) => (
  title: r.isDue ? l.notifyReminderTitle : l.notifyReminderTitleTomorrow,
  body: [
    if (r.due.isNotEmpty) l.notifyDueToday(r.due.join(', ')),
    if (r.overdue.isNotEmpty) l.notifyOverdue(r.overdue.join(', ')),
    if (r.pool.isNotEmpty) l.notifyUpForGrabs(r.pool.join(', ')),
    if (r.tomorrow.isNotEmpty) l.notifyTomorrow(r.tomorrow.join(', ')),
  ].join('\n'),
);

/// `YYYY-MM-DD` at [hour] o'clock, local time.
DateTime dayAt(String ymd, int hour) => DateTime(
  int.parse(ymd.substring(0, 4)),
  int.parse(ymd.substring(5, 7)),
  int.parse(ymd.substring(8, 10)),
  hour,
);

/// Days since 1970 of `YYYY-MM-DD`.
int epochDay(String ymd) =>
    DateTime.utc(
      int.parse(ymd.substring(0, 4)),
      int.parse(ymd.substring(5, 7)),
      int.parse(ymd.substring(8, 10)),
    ).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Whether [member] is away on [day]. With dates, the range decides
/// (open at either end); without, the status does, from [today] on.
bool isAwayOn(Member member, String day, String today) {
  final from = member.awayFrom;
  final until = member.awayUntil;
  if (from == null && until == null) {
    return member.status == MemberStatus.away;
  }
  return (from == null || from.compareTo(day) <= 0) &&
      (until == null || day.compareTo(until) <= 0);
}

/// `YYYY-MM-DD` plus [days] calendar days.
String addDays(String ymd, int days) {
  final d = DateTime.utc(
    int.parse(ymd.substring(0, 4)),
    int.parse(ymd.substring(5, 7)),
    int.parse(ymd.substring(8, 10)) + days,
  );
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// A hash that is the same in every run and on every platform
/// (`String.hashCode` isn't), for picking texts and notification ids.
int stableHash(String s) {
  var h = 0;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}
