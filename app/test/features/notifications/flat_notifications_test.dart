import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/domain/cleaning_alerts.dart';
import 'package:flatzhare/features/notifications/application/flat_notifications.dart';
import 'package:flatzhare/features/notifications/domain/check_schedule.dart';
import 'package:flatzhare/features/todos/domain/todo_alerts.dart';
import 'package:flatzhare/l10n/app_localizations_de.dart';
import 'package:flatzhare/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  final en = AppLocalizationsEn();

  CleaningOverview overviewWith(
    List<CleaningTask> tasks, {
    CleaningMode mode = CleaningMode.rotation,
    String today = '2026-11-27',
  }) => cleaningOverview(
    today: today,
    plans: [cleaningPlan('p', 'Plan', tasks, mode: mode)],
  );

  group('checkCompletions', () {
    final bathDone = cleaningTask(
      'bath',
      'Bathroom',
      assigneeId: 'me',
      state: TaskState.done,
      lastDoneOn: '2026-11-27',
      lastDoneBy: 'jonas',
      lastCompletionId: 'c2',
    );

    test('the first check only remembers', () {
      final r = checkCompletions(overviewWith([bathDone]), null, 'me');
      expect(r.alerts, isEmpty);
      expect(r.seen['bath']!.completions, ['c2']);
    });

    test('announces what someone else did, "for me" on my turn', () {
      final seen = {
        'bath': const SeenTask(completions: ['c1'], assigneeId: 'me'),
      };
      final r = checkCompletions(overviewWith([bathDone]), seen, 'me');
      expect(r.alerts, hasLength(1));
      expect(r.alerts.single.doerName, 'Jonas');
      expect(r.alerts.single.forMe, isTrue);
      expect(r.seen['bath']!.completions, ['c2', 'c1']);
    });

    test('pool tasks are never "for me"', () {
      final seen = {
        'bath': const SeenTask(completions: ['c1'], assigneeId: 'me'),
      };
      final r = checkCompletions(
        overviewWith([bathDone], mode: CleaningMode.pool),
        seen,
        'me',
      );
      expect(r.alerts.single.forMe, isFalse);
    });

    test('stays quiet for my own, known, undone and old completions', () {
      final seen = {
        'a': const SeenTask(completions: ['x']),
        'b': const SeenTask(completions: ['y', 'old']),
        'c': const SeenTask(completions: []),
        'd': const SeenTask(completions: []),
      };
      final tasks = [
        cleaningTask(
          'a',
          'Mine',
          lastDoneOn: '2026-11-27',
          lastDoneBy: 'me',
          lastCompletionId: 'm1',
        ),
        // Undo of y brings back an older completion this device knows.
        cleaningTask(
          'b',
          'Undone',
          lastDoneOn: '2026-11-20',
          lastDoneBy: 'jonas',
          lastCompletionId: 'old',
        ),
        cleaningTask(
          'c',
          'Last week',
          lastDoneOn: '2026-11-20',
          lastDoneBy: 'jonas',
          lastCompletionId: 'w1',
        ),
        cleaningTask(
          'd',
          'Yesterday',
          lastDoneOn: '2026-11-26',
          lastDoneBy: 'jonas',
          lastCompletionId: 'y1',
        ),
      ];
      final r = checkCompletions(overviewWith(tasks), seen, 'me');
      expect(r.alerts.map((a) => a.taskName), ['Yesterday']);
      expect(r.seen['b']!.completions, ['old', 'y']);
    });

    test('remembers at most three completions per task', () {
      final seen = {
        'bath': const SeenTask(completions: ['c1', 'c0', 'c-1']),
      };
      final r = checkCompletions(overviewWith([bathDone]), seen, 'me');
      expect(r.seen['bath']!.completions, ['c2', 'c1', 'c0']);
    });

    test('announces every task someone else did', () {
      final tasks = [
        for (var i = 0; i < 8; i++)
          cleaningTask(
            't$i',
            'Task $i',
            lastDoneOn: '2026-11-27',
            lastDoneBy: 'jonas',
            lastCompletionId: 'c$i',
          ),
      ];
      final r = checkCompletions(overviewWith(tasks), const {}, 'me');
      expect(r.alerts, hasLength(8));
      expect(r.seen, hasLength(8));
    });

    test('SeenTask survives JSON', () {
      final json = seenToJson({
        'bath': const SeenTask(completions: ['c2', 'c1'], assigneeId: 'me'),
      });
      final back = seenFromJson(json)!;
      expect(back['bath']!.completions, ['c2', 'c1']);
      expect(back['bath']!.assigneeId, 'me');
      expect(seenFromJson({'bad': 3}), isNull);
    });
  });

  group('texts', () {
    const alert = DoneAlert(
      taskId: 'bath',
      taskName: 'Bathroom',
      doerName: 'Jonas',
      completionId: 'c2',
      forMe: false,
    );

    test('a thank-you names the task and the doer, the same every time', () {
      final a = doneAlertsText(en, [alert]);
      expect(a.title, 'Bathroom is done');
      expect(a.body, contains('Jonas'));
      expect(doneAlertsText(en, [alert]).body, a.body);
    });

    test('several thank-yous: one line per doer', () {
      DoneAlert done(String task, String doer) => DoneAlert(
        taskId: task,
        taskName: task,
        doerName: doer,
        completionId: task,
        forMe: false,
      );
      final a = doneAlertsText(en, [
        done('Bathroom', 'Jonas'),
        done('Trash', 'Mia'),
        done('Kitchen', 'Jonas'),
      ]);
      expect(a.title, 'The flat is a bit cleaner');
      expect(a.body, 'Jonas did Bathroom, Kitchen\nMia did Trash');
    });

    test('"for me" says they did it for me, also in German', () {
      const forMe = DoneAlert(
        taskId: 'bath',
        taskName: 'Bad',
        doerName: 'Jonas',
        completionId: 'c2',
        forMe: true,
      );
      expect(doneAlertsText(en, [forMe]).body, en.notifyDidItForYou('Jonas'));
      final de = AppLocalizationsDe();
      expect(doneAlertsText(de, [forMe]).title, 'Bad ist erledigt');
    });

    test('a reminder has one line per kind', () {
      final text = reminderText(
        en,
        const Reminder(
          day: '2026-11-27',
          due: ['Bathroom', 'Trash'],
          overdue: ['Kitchen'],
          pool: [],
          tomorrow: ['Floors'],
        ),
      );
      expect(text.title, 'Putzplan tasks are up');
      expect(
        text.body,
        'Your turn today: Bathroom, Trash\nStill open: Kitchen\n'
        'Tomorrow: Floors',
      );
    });

    test('only tomorrow: says so in the title', () {
      final text = reminderText(
        en,
        const Reminder(
          day: '2026-11-27',
          due: [],
          overdue: [],
          pool: [],
          tomorrow: ['Floors'],
        ),
      );
      expect(text.title, 'Putzplan tasks tomorrow');
      expect(text.body, 'Tomorrow: Floors');
    });
  });

  group('planReminders', () {
    final me = member('me', 'Anna');

    test('my due and overdue tasks, and the pool, per day', () {
      final overview = cleaningOverview(
        plans: [
          cleaningPlan('r', 'Rotation', [
            cleaningTask('bath', 'Bathroom', dueOn: '2026-11-27'),
            cleaningTask('kitchen', 'Kitchen', dueOn: '2026-11-25'),
            cleaningTask('trash', 'Trash', dueOn: '2026-11-29'),
            cleaningTask('floor', 'Floors', assigneeId: 'jonas'),
          ]),
          cleaningPlan('p', 'Pool', [
            cleaningTask('vac', 'Vacuum', dueOn: '2026-11-28'),
          ], mode: CleaningMode.pool),
        ],
      );
      final r = planReminders(overview, me, days: 3);
      expect(r.map((x) => x.day), ['2026-11-27', '2026-11-28', '2026-11-29']);
      expect(r[0].due, ['Bathroom']);
      expect(r[0].overdue, ['Kitchen']);
      expect(r[0].pool, isEmpty);
      expect(r[0].tomorrow, ['Vacuum']);
      expect(r[1].overdue, ['Bathroom', 'Kitchen']);
      expect(r[1].pool, ['Vacuum']);
      expect(r[1].tomorrow, ['Trash']);
      expect(r[2].due, ['Trash']);
    });

    test('the day before: a heads-up, not for others or after I leave', () {
      final overview = overviewWith([
        cleaningTask('bath', 'Bathroom', dueOn: '2026-11-28'),
        cleaningTask('floor', 'Floors', dueOn: '2026-11-28', assigneeId: 'x'),
      ]);
      final r = planReminders(overview, me, days: 1);
      expect(r.single.isDue, isFalse);
      expect(r.single.tomorrow, ['Bathroom']);
      final leaving = me.copyWith(awayFrom: '2026-11-28');
      expect(planReminders(overview, leaving, days: 1), isEmpty);
    });

    test('done today: quiet until the day before it is due', () {
      final overview = overviewWith([
        cleaningTask(
          'bath',
          'Bathroom',
          dueOn: '2026-12-04',
          state: TaskState.done,
        ),
      ]);
      // Only the heads-up the day before it comes back.
      final r = planReminders(overview, me, days: 7);
      expect(r.single.day, '2026-12-03');
      expect(r.single.isDue, isFalse);
    });

    test('no reminders on away days', () {
      final overview = overviewWith([cleaningTask('bath', 'Bathroom')]);
      final away = me.copyWith(awayFrom: '2026-11-27', awayUntil: '2026-11-28');
      expect(planReminders(overview, away, days: 3).map((x) => x.day), [
        '2026-11-29',
      ]);
      expect(planReminders(overview, null), isEmpty);
    });
  });

  group('dates', () {
    test('isAwayOn: status without dates, the range with', () {
      final m = member('me', 'Anna');
      expect(isAwayOn(m, '2026-11-27', '2026-11-27'), isFalse);
      expect(
        isAwayOn(
          m.copyWith(status: MemberStatus.away),
          '2026-12-30',
          '2026-11-27',
        ),
        isTrue,
      );
      final from = m.copyWith(awayFrom: '2026-12-01');
      expect(isAwayOn(from, '2026-11-30', '2026-11-27'), isFalse);
      expect(isAwayOn(from, '2027-01-01', '2026-11-27'), isTrue);
    });

    test('addDays crosses months and years', () {
      expect(addDays('2026-11-30', 1), '2026-12-01');
      expect(addDays('2026-12-31', 1), '2027-01-01');
      expect(addDays('2026-03-01', -1), '2026-02-28');
    });

    test('stableHash is stable', () {
      expect(stableHash('c2'), stableHash('c2'));
      expect(stableHash(''), 0);
    });
  });

  group('notifyCleaning', () {
    final bathDone = cleaningTask(
      'bath',
      'Bathroom',
      state: TaskState.done,
      dueOn: '2026-12-04',
      lastDoneOn: '2026-11-27',
      lastDoneBy: 'jonas',
      lastCompletionId: 'c2',
    );
    final overview = overviewWith([
      bathDone,
      cleaningTask('trash', 'Trash', dueOn: '2026-11-28'),
    ]);

    Future<Map<String, SeenTask>?> run(
      FakeNotifications n, {
      CleaningOverview? of,
      Map<String, SeenTask>? seen = const {},
      AlertMode mode = AlertMode.show,
      DateTime? now,
    }) => notifyCleaning(
      overview: of ?? overview,
      seen: seen,
      meId: 'me',
      me: member('me', 'Anna'),
      notifications: n,
      l: en,
      mode: mode,
      now: now ?? DateTime(2026, 11, 27, 8),
    );

    test('one thank-you and a reminder each morning', () async {
      final n = FakeNotifications();
      final seen = await run(n);
      expect(n.shown.single.title, 'Bathroom is done');
      expect(n.shown.single.id, doneAlertId);
      expect(seen!['bath']!.completions, ['c2']);
      expect(n.scheduled.map((s) => s.at), [
        for (var d = 27; d <= 30; d++) DateTime(2026, 11, d, reminderHour),
        for (var d = 1; d <= 3; d++) DateTime(2026, 12, d, reminderHour),
      ]);
      // Bathroom is done today; Trash comes tomorrow, then runs late.
      expect(n.scheduled[0].title, 'Putzplan tasks tomorrow');
      expect(n.scheduled[0].body, 'Tomorrow: Trash');
      expect(n.scheduled[1].body, 'Your turn today: Trash');
      expect(n.scheduled[2].body, 'Still open: Trash');
      expect(n.scheduled.map((s) => s.id).toSet(), hasLength(7));
    });

    test('clears the old plan and yesterday, keeps none twice', () async {
      final n = FakeNotifications();
      final yesterday = reminderId('2026-11-26');
      n.shown.add((id: yesterday, title: 'old', body: ''));
      await run(n);
      await run(n);
      expect(n.shown.where((s) => s.id == yesterday), isEmpty);
      expect(n.scheduled, hasLength(7));
    });

    test("today's shown reminder stays while something is due", () async {
      final due = overviewWith([cleaningTask('trash', 'Trash')]);
      final today = reminderId('2026-11-27');
      final n = FakeNotifications();
      await run(n, of: due, now: DateTime(2026, 11, 27, 10));
      expect(n.cancelled, isNot(contains(today)));
      expect(n.scheduled.first.at, DateTime(2026, 11, 28, reminderHour));
      // Done: it goes.
      await run(
        n,
        of: overviewWith([bathDone]),
        now: DateTime(2026, 11, 27, 11),
      );
      expect(n.cancelled, contains(today));
    });

    test(
      'in front: remembers quietly; no scheduling where it can not',
      () async {
        final n = FakeNotifications(canSchedule: false);
        final seen = await run(n, mode: AlertMode.remember);
        expect(n.shown, isEmpty);
        expect(n.scheduled, isEmpty);
        expect(seen!['bath']!.completions, ['c2']);
      },
    );

    test('at night: holds the news for the morning', () async {
      final n = FakeNotifications();
      final seen = await run(n, mode: AlertMode.hold);
      expect(n.shown, isEmpty);
      expect(seen, isEmpty);
      // The first check ever still remembers, so it never replays.
      final first = await run(n, seen: null, mode: AlertMode.hold);
      expect(first!['bath']!.completions, ['c2']);
    });
  });

  group('notifyTodos', () {
    Todo important(String id, {String by = 'jonas', bool done = false}) => todo(
      id,
      'Buy $id',
      priority: true,
      createdBy: by,
      createdAt: DateTime.utc(2026, 11, 27, int.parse(id.substring(1))),
      doneAt: done ? DateTime.utc(2026, 11, 27) : null,
    );

    Future<List<String>?> run(
      FakeNotifications n,
      List<Todo> items,
      List<String>? seen, {
      AlertMode mode = AlertMode.show,
    }) => notifyTodos(
      items: items,
      seen: seen,
      meId: 'me',
      notifications: n,
      l: en,
      mode: mode,
    );

    test('one alert for new important to-dos by others', () async {
      final n = FakeNotifications();
      final items = [
        important('t3'),
        important('t1'),
        important('t2', by: 'me'),
        important('t4', done: true),
        important('t5').copyWith(priority: false),
      ];
      final seen = await run(n, items, ['t0']);
      expect(n.shown.single.id, todoAlertId);
      expect(n.shown.single.title, 'New important to-dos');
      expect(n.shown.single.body, 'Buy t1, Buy t3');
      expect(seen, ['t1', 't2', 't3']);
      await run(n, items, seen);
      expect(n.shown, hasLength(1));
    });

    test('the first check, in front and at night', () async {
      final n = FakeNotifications();
      expect(await run(n, [important('t1')], null), ['t1']);
      expect(n.shown, isEmpty);
      expect(await run(n, [important('t1')], [], mode: AlertMode.remember), [
        't1',
      ]);
      expect(
        await run(n, [important('t1')], [], mode: AlertMode.hold),
        isEmpty,
      );
      expect(n.shown, isEmpty);
    });

    test('says "to-do" for one, also in German', () {
      expect(todoAlertText(en, [important('t1')]).title, 'New important to-do');
      expect(
        todoAlertText(AppLocalizationsDe(), [
          important('t1'),
          important('t2'),
        ]).title,
        'Neue wichtige To-dos',
      );
    });
  });

  group('check schedule', () {
    test('the next morning slot, with a margin', () {
      expect(
        nextCheckAt(DateTime(2026, 11, 27, 6)),
        DateTime(2026, 11, 27, 7, 30),
      );
      expect(
        nextCheckAt(DateTime(2026, 11, 27, 7, 25)),
        DateTime(2026, 11, 27, 10, 30),
      );
      expect(
        nextCheckAt(DateTime(2026, 11, 27, 10, 10)),
        DateTime(2026, 11, 28, 7, 30),
      );
      expect(
        nextCheckAt(DateTime(2026, 12, 31, 23)),
        DateTime(2027, 1, 1, 7, 30),
      );
    });

    test('quiet at night, remembers in front', () {
      expect(
        alertMode(inFront: false, now: DateTime(2026, 11, 27, 22)),
        AlertMode.hold,
      );
      expect(
        alertMode(inFront: false, now: DateTime(2026, 11, 27, 6, 59)),
        AlertMode.hold,
      );
      expect(
        alertMode(inFront: false, now: DateTime(2026, 11, 27, 7)),
        AlertMode.show,
      );
      expect(
        alertMode(inFront: true, now: DateTime(2026, 11, 27, 12)),
        AlertMode.remember,
      );
    });
  });
}
